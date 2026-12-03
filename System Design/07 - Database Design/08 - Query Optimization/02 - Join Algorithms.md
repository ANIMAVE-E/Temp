# Join Algorithms

*Database Design › Query Optimization*

Source: https://algorithmxlr8.io/database-design/join-algorithms

The Joins lesson taught which rows INNER and LEFT JOIN keep. This lesson is about how the engine produces them. A database has three ways to match rows from two tables and the planner picks one per join from row estimates and available indexes. The Hash Index lesson promised hash joins and here they are.

![Nested Loop probes per outer row and needs an index. Hash Join builds on the smaller input and needs equality. Merge Join walks sorted inputs and may need a Sort](../images/join-algorithms/overview.png)

*Three join algorithms with their best case and their weak spot.*

This lesson covers each algorithm and how the planner chooses and orders joins. Practical rules and an oil mill in Himmatnagar follow before a demo that counts the work of each algorithm. Every PostgreSQL plan came from PostgreSQL 17.11 on 2,000 shops and 5,00,000 orders with parallel workers turned off.

---

## 1. Understanding the Words

These words appear on every join node in a plan.

| Term | Meaning |
|---|---|
| Outer input | The side the join reads first and loops over |
| Inner input | The side searched or probed for each outer row |
| Probe | One lookup on the inner side for one outer value |
| Build side | The input a Hash Join loads into its hash table |
| Batch | One slice of a hash join that did not fit in memory |
| work_mem | Memory one sort or hash step may use before it writes temp files |

> 💡 **Think of It Like This**
> 
> Think about the results desk at a town marathon. One volunteer holds the runner register with bib numbers. Another holds finish slips that each show a bib and a time. Every name needs its time.
> 
> A tired volunteer reads the whole slip pile for each name. A smarter desk files slips in a box with a divider per bib. Another volunteer sorts the shorter pile into ten envelopes by the last digit of the bib and checks one envelope per slip. Envelopes that do not fit on the desk wait in a cupboard for a second round. If both piles come in bib order two fingers walk down them together.
> 
> **The register is the outer input and the slips are the inner input. Reading every slip per name is a Nested Loop with no index and the divided box is an index nested loop. The envelopes are a Hash Join and the cupboard rounds are batches. Two fingers on sorted piles are a Merge Join. The race director choosing a method is the planner.**

---

## 2. Nested Loop Join

Nested Loop is the simplest join. For each outer row it searches the inner side for matches.

```plaintext
for each row s in shops            outer input
  for each matching row o in orders   inner input probed once per s
    emit (s, o)
```

Its cost is outer rows times one probe. An index on the inner column makes a probe a short B tree walk. Without one each probe reads the whole inner table so the total is n times m. Here three shops join 5,00,000 orders before and after an index on orders.shop_id.

```plaintext
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.name, o.ordered_on, o.tins
FROM shops s JOIN orders o ON o.shop_id = s.id
WHERE s.id IN (42, 77, 1290);

No index on orders.shop_id
 Hash Join  (cost=16.92..9517.20 rows=750 width=17) (actual time=0.035..31.446 rows=750 loops=1)
   Hash Cond: (o.shop_id = s.id)
   Buffers: shared hit=3191
   ->  Seq Scan on orders o  (cost=0.00..8185.00 rows=500000 width=12) (actual time=0.004..19.064 rows=500000 loops=1)
   ->  Hash  (cost=16.89..16.89 rows=3 width=13) (actual time=0.011..0.011 rows=3 loops=1)
 Execution Time: 31.479 ms

After CREATE INDEX orders_shop_id_idx ON orders (shop_id)
 Nested Loop  (cost=6.64..2206.20 rows=750 width=17) (actual time=0.029..0.464 rows=750 loops=1)
   Buffers: shared hit=762 read=4
   ->  Index Scan using shops_pkey on shops s  (cost=0.28..16.89 rows=3 width=13) (actual time=0.003..0.005 rows=3 loops=1)
         Index Cond: (id = ANY ('{42,77,1290}'::integer[]))
   ->  Bitmap Heap Scan on orders o  (cost=6.36..727.27 rows=250 width=12) (actual time=0.022..0.145 rows=250 loops=3)
         Recheck Cond: (s.id = shop_id)
         ->  Bitmap Index Scan on orders_shop_id_idx  (cost=0.00..6.30 rows=250 width=0) (actual time=0.011..0.011 rows=250 loops=3)
               Index Cond: (shop_id = s.id)
 Execution Time: 0.486 ms
```

Without the index three full scans of orders would cost more than one scan feeding a Hash Join. With it the inner side ran `loops=3` with 250 orders per probe and time fell from 31 ms to under half a millisecond.

For all 50 shops of one salesman the planner kept the Hash Join even with the index. Fetching 12,500 scattered rows shop by shop costs more than one ordered pass. Index nested loop wins only for a small outer side.

MySQL used block nested loop for joins with no usable index. It buffered outer rows in join_buffer_size memory and scanned the inner table once per buffer. MySQL 8.0.18 brought hash join for equality joins and from 8.0.20 hash join replaced block nested loop entirely.

---

## 3. Hash Join

Hash Join works in two phases. It builds a hash table on one input and then probes it with every row of the other.

```plaintext
EXPLAIN ANALYZE
SELECT s.taluka, sum(o.amount) FROM orders o JOIN shops s ON s.id = o.shop_id GROUP BY s.taluka;

 HashAggregate  (cost=12059.28..12059.38 rows=8 width=39) (actual time=73.858..73.859 rows=8 loops=1)
   Group Key: s.taluka
   ->  Hash Join  (cost=59.00..9559.28 rows=500000 width=13) (actual time=0.187..43.095 rows=500000 loops=1)
         Hash Cond: (o.shop_id = s.id)
         ->  Seq Scan on orders o  (cost=0.00..8185.00 rows=500000 width=10) (actual time=0.004..17.013 rows=500000 loops=1)
         ->  Hash  (cost=34.00..34.00 rows=2000 width=11) (actual time=0.179..0.179 rows=2000 loops=1)
               Buckets: 2048  Batches: 1  Memory Usage: 104kB
               ->  Seq Scan on shops s  (cost=0.00..34.00 rows=2000 width=11) (actual time=0.001..0.084 rows=2000 loops=1)
 Execution Time: 73.892 ms
```

- **The Hash node is the build side.** Here 2,000 shops went into 2,048 buckets in 104 kB.
- **The other child probes.** Every order looked in a single bucket.
- **No index was needed.** Each input was read once so work grows with n plus m.
- **Startup cost is the build.** No row comes out until the table is complete.

A hash only answers whether two keys are equal. So Hash Join needs an equality condition. A range join between orders and discount slabs fell back to a Nested Loop that checked every pair.

```plaintext
EXPLAIN SELECT o.id, d.pct FROM orders o JOIN discount_slabs d ON o.tins BETWEEN d.min_tins AND d.max_tins;

 Nested Loop  (cost=0.00..34436.04 rows=166667 width=8)
   Join Filter: ((o.tins >= d.min_tins) AND (o.tins <= d.max_tins))
   ->  Seq Scan on orders o  (cost=0.00..8185.00 rows=500000 width=8)
   ->  Materialize  (cost=0.00..1.04 rows=3 width=12)
         ->  Seq Scan on discount_slabs d  (cost=0.00..1.03 rows=3 width=12)
```

---

## 4. When the Hash Table Outgrows Memory

The build side must fit in memory. A hash table in PostgreSQL may use work_mem times hash_mem_multiplier which by default is 4 MB times 2.

![The smaller input is hashed in the build phase. If it fits in memory there is one batch and otherwise extra batches go to temp files before the larger input probes](../images/join-algorithms/hash.png)

*Build on the smaller side and split into batches when memory runs out.*

This join matches 4,50,000 deliveries with every order. The planner hashed deliveries because it is the smaller input. It ran once with work_mem at 1 MB and once at 32 MB.

```plaintext
SET work_mem = '1MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT d.vehicle, sum(o.tins) FROM orders o JOIN deliveries d ON d.order_id = o.id GROUP BY d.vehicle;

   ->  Hash Join  (cost=15190.00..30793.51 rows=450000 width=14) (actual time=36.449..115.525 rows=450000 loops=1)
         Hash Cond: (o.id = d.order_id)
         Buffers: shared hit=6052, temp read=3469 written=3469
         ->  Seq Scan on orders o  (cost=0.00..8185.00 rows=500000 width=8) (actual time=0.003..16.982 rows=500000 loops=1)
         ->  Hash  (cost=7367.00..7367.00 rows=450000 width=14) (actual time=36.064..36.064 rows=450000 loops=1)
               Buckets: 65536  Batches: 16  Memory Usage: 1832kB
               Buffers: shared hit=2867, temp written=1845
 Execution Time: 137.872 ms

SET work_mem = '32MB';
         ->  Hash  (cost=7367.00..7367.00 rows=450000 width=14) (actual time=28.704..28.704 rows=450000 loops=1)
               Buckets: 524288  Batches: 1  Memory Usage: 25190kB
               Buffers: shared hit=2867
 Execution Time: 109.582 ms
```

At 1 MB the table was cut into 16 batches. PostgreSQL kept one batch in memory and wrote the rest of both inputs to temp files by hash value. Then it joined each pair of files in turn and `temp read=3469` counts those pages. At 32 MB everything fit in 25 MB.

Batches above 1 mean disk work. On a busy server with slow disks that gap grows far wider.

---

## 5. Merge Join

Merge Join needs both inputs sorted on the join key. It walks them together like a zip and reads each input about once.

![The current shop and current order are compared at each step. The smaller key reads its next row and equal keys output a row](../images/join-algorithms/merge.png)

*Two sorted inputs read once each.*

Here both primary keys supplied the order.

```plaintext
EXPLAIN ANALYZE
SELECT o.id, o.tins, d.delivered_on FROM orders o JOIN deliveries d ON d.order_id = o.id ORDER BY o.id;

 Merge Join  (cost=1.65..37623.32 rows=450000 width=12) (actual time=0.012..83.931 rows=450000 loops=1)
   Merge Cond: (o.id = d.order_id)
   ->  Index Scan using orders_pkey on orders o  (cost=0.42..16184.42 rows=500000 width=8) (actual time=0.005..29.503 rows=500000 loops=1)
   ->  Index Scan using deliveries_pkey on deliveries d  (cost=0.42..14564.42 rows=450000 width=8) (actual time=0.005..21.872 rows=450000 loops=1)
 Execution Time: 91.044 ms
```

The query also asked for ORDER BY o.id. Merge Join hands rows out already in that order so no Sort sits on top. When one side has no index an explicit Sort feeds the merge. The invoices table below has no index at all.

```plaintext
 Merge Join  (cost=47313.11..69564.13 rows=375000 width=17) (actual time=26.224..96.666 rows=350000 loops=1)
   Merge Cond: (d.order_id = i.order_id)
   ->  Index Scan using deliveries_pkey on deliveries d  (cost=0.42..14564.42 rows=450000 width=8) (actual time=0.004..19.376 rows=450000 loops=1)
   ->  Materialize  (cost=47312.50..49187.50 rows=375000 width=13) (actual time=26.217..47.204 rows=375000 loops=1)
         ->  Sort  (cost=47312.50..48250.00 rows=375000 width=13) (actual time=26.216..35.100 rows=375000 loops=1)
               Sort Key: i.order_id
               Sort Method: external merge  Disk: 9520kB
```

Materialize keeps the sorted rows so the merge can rewind when a key repeats on the outer side. Merge Join works with equality and suits large inputs that are sorted already or must come out sorted.

---

## 6. How the Planner Chooses

The planner prices each algorithm from estimated rows and usable indexes and keeps the cheapest.

![Row estimates feed the choice. Non equality joins get a Nested Loop. Few outer rows with an index give an index Nested Loop. Sorted inputs give a Merge Join and otherwise a Hash Join](../images/join-algorithms/choose.png)

*A rough picture of how the planner picks a join.*

- **Nested Loop**: A handful of outer rows and an indexed inner column. Also the only choice for range joins.
- **Hash Join**: Two big unsorted inputs joined on equality with memory for the smaller one.
- **Merge Join**: Both inputs sorted by indexes or a query that needs that order anyway.
- **Bad estimate**: Expect 1 outer row and get 2 lakh and the inner scan repeats 2 lakh times.

A Nested Loop that expects one outer row looks almost free. With stale statistics the real count can be thousands of times larger and that loop becomes the slowest plan on the server. Section 9 shows exactly that.

> **Golden Rule**
> 
> Read the rows estimate on both inputs of every join node before you blame the algorithm. A wrong algorithm is usually a wrong estimate.

---

## 7. Join Order

A query with three tables has several possible orders. The planner reorders inner joins freely because the result does not change.

```plaintext
EXPLAIN SELECT s.name, o.id, d.vehicle
FROM deliveries d JOIN orders o ON o.id = d.order_id JOIN shops s ON s.id = o.shop_id
WHERE s.id = 42;

 Nested Loop  (cost=7.05..2755.92 rows=224 width=23)
   ->  Index Scan using shops_pkey on shops s  (cost=0.28..8.29 rows=1 width=13)
         Index Cond: (id = 42)
   ->  Nested Loop  (cost=6.77..2745.38 rows=224 width=18)
         ->  Bitmap Heap Scan on orders o  (cost=6.35..771.82 rows=249 width=8)
               Recheck Cond: (shop_id = 42)
         ->  Index Scan using deliveries_pkey on deliveries d  (cost=0.42..7.93 rows=1 width=14)
               Index Cond: (order_id = o.id)
```

The query was written deliveries first. Yet the plan starts from the one shop and finds its 249 orders before probing deliveries by primary key. PostgreSQL even copied `s.id = 42` into `shop_id = 42` for the orders scan.

- **join_collapse_limit.** Its value of 8 is how many tables in an explicit JOIN list PostgreSQL will reorder. Beyond that it keeps the written grouping.
- **Outer joins.** A LEFT JOIN must keep every row of its left side. Only a few reorderings stay safe so the written order matters more.

---

## 8. Practical Rules for Fast Joins

Most slow joins share a few causes.

- **Index the foreign key on the inner side.** Foreign Keys showed PostgreSQL never indexes the child column for you and What Is Indexing showed why a lookup beats a scan.
- **Raise work_mem per session for big reports.** Run `SET work_mem = '256MB'` in the reporting connection only. The limit applies to each sort and hash node so a high global value can exhaust memory.
- **Run ANALYZE after bulk loads.** Fresh rows with old statistics give wrong estimates and wrong algorithms.
- **Keep functions and casts off join columns.** They hide the index and spoil the estimate.

Here the salesman app sent shop ids as text. Casting the indexed column broke the probe while casting the other side kept it.

```plaintext
ON o.shop_id::text = v.shop_ref
   ->  Hash Join  (cost=1.07..11386.07 rows=7500 width=3) (actual time=0.049..39.082 rows=750 loops=1)
         Hash Cond: ((o.shop_id)::text = v.shop_ref)
         ->  Seq Scan on orders o  (cost=0.00..8185.00 rows=500000 width=4) (actual time=0.007..17.718 rows=500000 loops=1)
 Execution Time: 39.183 ms

ON o.shop_id = v.shop_ref::int
   ->  Nested Loop  (cost=6.37..2194.11 rows=750 width=3) (actual time=0.030..0.326 rows=750 loops=1)
         ->  Bitmap Heap Scan on orders o  (cost=6.37..728.53 rows=250 width=4) (actual time=0.025..0.099 rows=250 loops=3)
               Recheck Cond: (shop_id = (v.shop_ref)::integer)
 Execution Time: 0.369 ms
```

The cast also made the estimate 7,500 rows against a real 750. Storing shop_ref as an integer is the real fix.

---

## 9. A Real Story: The Diwali Scheme in Himmatnagar

Himmatnagar is the main town of Sabarkantha district in north Gujarat where groundnut feeds many small oil mills.

Rushabh Panchal runs one such mill that sells 15 litre oil tins to 2,000 grocery shops. Each Diwali a shop that crosses its October target earns bonus tins. Developer Falguni Gajjar built the system on PostgreSQL 17. At scheme close a job copies scheme orders from the salesmen app into orders. In the same transaction it compares each shop's tins with shop_targets.

In 2025 the job copied 2 lakh scheme orders. The admin screen called it through an API with a 10 second timeout. The query ran past 16 seconds so the call was cut and the transaction rolled back. Office staff pressed the button again for an hour while salesmen struggled to book orders. Shopkeepers got their bonus messages the next afternoon.

![Two lakh orders inserted in one transaction met old statistics so the planner expected 1 row and picked a Nested Loop. Forty crore checks took 16 seconds until ANALYZE gave a Hash Join in 40 ms](../images/join-algorithms/story.png)

*One stale estimate turned a 40 ms join into 16 seconds.*

Falguni rebuilt the case on a copy with the same tables and ran the query under EXPLAIN ANALYZE.

```plaintext
 Nested Loop  (cost=0.00..11223.00 rows=1 width=12) (actual time=0.087..16528.275 rows=200000 loops=1)
   Join Filter: (o.shop_id = t.shop_id)
   Rows Removed by Join Filter: 399800000
   ->  Seq Scan on orders o  (cost=0.00..11162.00 rows=1 width=8) (actual time=0.004..47.167 rows=200000 loops=1)
         Filter: (scheme = 'DIWALI25'::text)
   ->  Seq Scan on shop_targets t  (cost=0.00..36.00 rows=2000 width=8) (actual time=0.001..0.049 rows=2000 loops=200000)
 Execution Time: 16561.969 ms

After ANALYZE orders inside the same transaction
   ->  Hash Join  (cost=61.00..16451.04 rows=198403 width=12) (actual time=0.158..31.154 rows=200000 loops=1)
         Hash Cond: (o.shop_id = t.shop_id)
         ->  Seq Scan on orders o  (cost=0.00..13662.00 rows=198403 width=8) (actual time=0.004..19.809 rows=200000 loops=1)
 Execution Time: 40.428 ms
```

> 💡 **Step by Step**
> 
> - She saw `rows=1` estimated against 2,00,000 actual on the orders scan.
> - The last ANALYZE ran before the scheme so DIWALI25 was missing from the statistics. Each retry rolled back so autovacuum never saw the rows.
> - The planner scanned all 2,000 targets per order and the Join Filter threw away 39,98,00,000 pairs.
> - She added `ANALYZE orders` right after the insert. ANALYZE works inside a transaction and sees its own new rows.
> - The plan became a Hash Join on the 2,000 targets and the query took 40 ms.
> - She added an index on shop_targets (shop_id, month) and moved the job to a background worker with no gateway timeout.

The 2026 scheme closed in under 3 seconds from button to bonus messages.

---

## 10. Count the Work of Each Join

This demo joins 2,000 shops to 50,000 orders with all three algorithms in plain JavaScript and counts the work. Then it reads SQLite plans.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

let seed = 3831;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const fmt = (n) => n.toLocaleString("en-IN");

const SHOPS = 2000;
const ORDERS = 50000;
const TALUKAS = ["Himmatnagar", "Idar", "Prantij", "Talod", "Vadali", "Khedbrahma"];

const shops = [];
for (let id = 1; id <= SHOPS; id++) shops.push({ id, taluka: TALUKAS[id % 6], salesman: 1 + (id % 40) });
const orders = [];
for (let id = 1; id <= ORDERS; id++) orders.push({ id, shopId: 1 + Math.floor(rand() * 2100), tins: 1 + Math.floor(rand() * 12) });

const report = (label, rows, work) => console.log(`  ${label.padEnd(34)} rows ${fmt(rows).padStart(6)}   ${work}`);

const nestedLoop = (outer, inner) => {
  let checks = 0;
  let rows = 0;
  for (const s of outer) {
    for (const o of inner) {
      checks++;
      if (o.shopId === s.id) rows++;
    }
  }
  return { rows, checks };
};

const ordersByShop = new Map();
for (const o of orders) {
  if (!ordersByShop.has(o.shopId)) ordersByShop.set(o.shopId, []);
  ordersByShop.get(o.shopId).push(o);
}
const indexNestedLoop = (outer) => {
  let probes = 0;
  let rows = 0;
  for (const s of outer) {
    probes++;
    rows += (ordersByShop.get(s.id) ?? []).length;
  }
  return { rows, probes };
};

const hashJoin = (small, big) => {
  const table = new Map();
  let built = 0;
  for (const s of small) {
    table.set(s.id, s);
    built++;
  }
  let probes = 0;
  let rows = 0;
  for (const o of big) {
    probes++;
    if (table.has(o.shopId)) rows++;
  }
  return { rows, built, probes };
};

const mergeJoin = (left, right) => {
  let i = 0;
  let j = 0;
  let steps = 0;
  let rows = 0;
  while (i < left.length && j < right.length) {
    steps++;
    if (left[i].id < right[j].shopId) i++;
    else if (left[i].id > right[j].shopId) j++;
    else {
      rows++;
      j++;
    }
  }
  return { rows, steps };
};

console.log(`1. Join ${fmt(SHOPS)} shops to ${fmt(ORDERS)} orders on shop id`);
const nl = nestedLoop(shops, orders);
report("Nested loop and no index", nl.rows, `${fmt(nl.checks)} comparisons`);
const inl = indexNestedLoop(shops);
report("Nested loop with a Map index", inl.rows, `${fmt(inl.probes)} index probes`);
const hj = hashJoin(shops, orders);
report("Hash join built on shops", hj.rows, `${fmt(hj.built)} built and ${fmt(hj.probes)} probes`);
const sortedOrders = [...orders].sort((a, b) => a.shopId - b.shopId || a.id - b.id);
const mj = mergeJoin(shops, sortedOrders);
report("Merge join on sorted inputs", mj.rows, `${fmt(mj.steps)} steps`);
const orphans = orders.filter((o) => o.shopId > SHOPS).length;
console.log(`  orders whose shop id is above ${fmt(SHOPS)} and match nothing ${fmt(orphans)}`);
console.log(`  all four row counts equal ${[nl.rows, inl.rows, hj.rows, mj.rows].every((r) => r === nl.rows)}`);

console.log("\n2. Only the 50 shops of salesman 10 as the outer side");
const mine = shops.filter((s) => s.salesman === 10);
const nl10 = nestedLoop(mine, orders);
report("Nested loop and no index", nl10.rows, `${fmt(nl10.checks)} comparisons`);
const inl10 = indexNestedLoop(mine);
report("Nested loop with a Map index", inl10.rows, `${fmt(inl10.probes)} index probes`);
const hj10 = hashJoin(mine, orders);
report("Hash join built on 50 shops", hj10.rows, `${fmt(hj10.built)} built and ${fmt(hj10.probes)} probes`);

console.log("\n3. SQLite plans for the same joins");
const db = new DatabaseSync(":memory:");
db.exec(`
  CREATE TABLE shops (id INTEGER PRIMARY KEY, taluka TEXT NOT NULL, salesman_id INTEGER NOT NULL);
  CREATE TABLE orders (id INTEGER PRIMARY KEY, shop_id INTEGER NOT NULL, tins INTEGER NOT NULL);
  CREATE TABLE targets (shop_id INTEGER NOT NULL, month TEXT NOT NULL, target_tins INTEGER NOT NULL);
`);
const putShop = db.prepare("INSERT INTO shops VALUES (?, ?, ?)");
const putOrder = db.prepare("INSERT INTO orders VALUES (?, ?, ?)");
const putTarget = db.prepare("INSERT INTO targets VALUES (?, ?, ?)");
db.exec("BEGIN");
for (const s of shops) {
  putShop.run(s.id, s.taluka, s.salesman);
  putTarget.run(s.id, "2025-10", 300 + (s.id % 200));
}
for (const o of orders) putOrder.run(o.id, o.shopId, o.tins);
db.exec("COMMIT");

const plan = (label, sql) => {
  console.log(`  ${label}`);
  for (const r of db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all()) console.log(`    ${r.detail}`);
  console.log(`    result ${fmt(db.prepare(`SELECT count(*) AS n FROM (${sql})`).get().n)} rows`);
};
const BY_FK = "SELECT s.id, o.tins FROM shops s JOIN orders o ON o.shop_id = s.id WHERE s.salesman_id = 10";
const NO_INDEX = "SELECT t.shop_id, o.tins FROM targets t JOIN orders o ON o.shop_id = t.shop_id WHERE t.target_tins > 480";
plan("a. Salesman 10 join and no index on orders.shop_id", BY_FK);
plan("b. targets join orders and neither column has an index", NO_INDEX);
db.exec("PRAGMA automatic_index = OFF");
plan("c. Query b with PRAGMA automatic_index = OFF", NO_INDEX);
db.exec("PRAGMA automatic_index = ON");
db.exec("CREATE INDEX orders_shop_id ON orders (shop_id)");
plan("d. Query a after CREATE INDEX orders_shop_id ON orders (shop_id)", BY_FK);
plan("e. Query b with the new index", NO_INDEX);
plan("f. Query a with o.shop_id + 0 on the join column", "SELECT s.id, o.tins FROM shops s JOIN orders o ON o.shop_id + 0 = s.id WHERE s.salesman_id = 10");
```

Save the file as join_algorithms.mjs and run `node join_algorithms.mjs` in a terminal.

```plaintext
1. Join 2,000 shops to 50,000 orders on shop id
  Nested loop and no index           rows 47,624   10,00,00,000 comparisons
  Nested loop with a Map index       rows 47,624   2,000 index probes
  Hash join built on shops           rows 47,624   2,000 built and 50,000 probes
  Merge join on sorted inputs        rows 47,624   49,624 steps
  orders whose shop id is above 2,000 and match nothing 2,376
  all four row counts equal true

2. Only the 50 shops of salesman 10 as the outer side
  Nested loop and no index           rows  1,194   25,00,000 comparisons
  Nested loop with a Map index       rows  1,194   50 index probes
  Hash join built on 50 shops        rows  1,194   50 built and 50,000 probes

3. SQLite plans for the same joins
  a. Salesman 10 join and no index on orders.shop_id
    SCAN o
    SEARCH s USING INTEGER PRIMARY KEY (rowid=?)
    result 1,194 rows
  b. targets join orders and neither column has an index
    SCAN t
    BLOOM FILTER ON o (shop_id=?)
    SEARCH o USING AUTOMATIC COVERING INDEX (shop_id=?)
    result 4,519 rows
  c. Query b with PRAGMA automatic_index = OFF
    SCAN t
    SCAN o
    result 4,519 rows
  d. Query a after CREATE INDEX orders_shop_id ON orders (shop_id)
    SCAN s
    SEARCH o USING INDEX orders_shop_id (shop_id=?)
    result 1,194 rows
  e. Query b with the new index
    SCAN t
    SEARCH o USING INDEX orders_shop_id (shop_id=?)
    result 4,519 rows
  f. Query a with o.shop_id + 0 on the join column
    SCAN o
    SEARCH s USING INTEGER PRIMARY KEY (rowid=?)
    result 1,194 rows
```

Here is what each part of the code does.

1. **The data.** A fixed seed gives shop ids up to 2,100 so some orders match nothing.
2. **nestedLoop.** Compares every outer row with every inner row.
3. **indexNestedLoop.** A Map from shop id to orders acts as the index.
4. **hashJoin.** Builds a Map on the smaller input and probes it with the bigger one.
5. **mergeJoin.** Walks both sorted inputs with two pointers.
6. **plan.** Prints the SQLite plan and the row count.

All four methods return 47,624 rows. The plain loop needed 10 crore comparisons while hashing needed 52,000 operations. With only 50 outer shops the Map index needed 50 probes and the hash join still read every order.

SQLite has only nested loop joins. In plan a it turned the join around to use the shops primary key. With no index on either column it built an automatic covering index for this one query plus a Bloom filter to skip misses. Turning that off left two scans. A real index flipped plan d to start from shops and `o.shop_id + 0` took it away again.

Try these changes yourself.

1. Build the hash table on orders instead of shops and compare how many entries it must hold.
2. Pass the unsorted orders array to mergeJoin and see the row count go wrong.
3. Run plan b with `t.target_tins > 0` and see whether SQLite still builds the automatic index.

---

## 11. Common Mistakes

These show up in reviews often.

- Leaving the foreign key column of a big child table unindexed.
- Setting work_mem to gigabytes for the whole server.
- Ignoring `Batches: 16` or temp written pages under a Hash node.
- Querying freshly loaded rows before ANALYZE.
- Casting or wrapping the indexed join column in a function.

---

## 12. Interview Questions

These come up in backend and DBMS rounds.

| Question | Short Answer |
|---|---|
| What are the three join algorithms? | Nested Loop and Hash Join and Merge Join. |
| When is a nested loop join the best choice? | When the outer side is small and the inner join column is indexed. |
| Which side does a hash join build on? | The smaller input. The larger one probes it. |
| Why can a hash join not handle a range condition? | A hash only tells whether two keys are equal. |
| What does Batches: 8 under a Hash node mean? | The hash table did not fit in work_mem so it spilled to temp files. |
| When does the planner pick a merge join? | Large inputs already sorted on the key or output that must be sorted. |
| Why would a fast query suddenly use a slow nested loop? | A stale estimate expected a few outer rows. Run ANALYZE and compare. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Nested Loop probes the inner side per outer row and needs an index to be cheap.
- Hash Join builds on the smaller input and probes with the other on equality only.
- A hash table past work_mem times hash_mem_multiplier spills in batches.
- Merge Join walks two sorted inputs and uses an index or an explicit Sort.
- The planner picks from row estimates so stale statistics pick the wrong join.
- Index foreign keys and run ANALYZE after loads.

The next lesson **Slow Query Optimization** turns these plans into a routine for finding and fixing the slowest queries in production.
