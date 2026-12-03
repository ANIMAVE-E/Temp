# BRIN Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/brin-index

Some tables only grow at one end. Sensor readings and logs and audit events arrive in time order and rarely change. Such a table reaches crores of rows and a B tree on its time column grows into gigabytes. BRIN stands for Block Range INdex. It keeps one tiny summary for each run of table pages and by default that is just the lowest and highest value. What is Indexing? called it tiny summaries for huge ordered tables.

![Four ranges of 128 pages carry time spans. A query for 07:30 to 07:50 reads only range 3 and rechecks its rows](../images/brin-index/overview.png)

*One summary per range lets a query skip almost the whole table.*

This lesson covers how summaries are stored and used and why physical order decides everything. Range size and new pages and operator classes follow with a comparison against B tree and partitioning. A solar plant operator in Pavagada and a plain JavaScript BRIN close it.

---

## 1. Understanding the Words

These words appear in the PostgreSQL docs and in query plans.

| Term | Meaning |
|---|---|
| Block range | A run of neighbouring 8 kB table pages that share one summary |
| `pages_per_range` | Pages in each range. It is 128 unless changed so one range is 1 MB of table |
| Summary | What BRIN stores per range. The minmax class keeps the min and max |
| Correlation | How closely value order follows the physical order of rows |
| Lossy and recheck | The index names whole pages so every row on them is tested again |
| Summarization | Building the summary of a range. Fresh ranges wait for it |

> 💡 **Think of It Like This**
> 
> Think about the cupboard of a photo studio in your town. The studio fills one external hard disk after another with the functions it shoots. Each full disk gets a label with its first and last date such as 4 January to 21 February. No list says which folder holds which function.
> 
> For photos from 9 February the owner plugs in only disks whose labels cover that day and browses every folder on them.
> 
> Once an assistant copied an old March function onto the newest disk. Its label became March to October so it gets plugged in for every search in that span. The disk being filled has no label and is always checked. Smaller disks mean more labels and less browsing. Once a year he copies everything again in date order.
> 
> **The cupboard is the table and each disk is a block range. Labels are min and max summaries and together they form the BRIN index. Browsing folders is the recheck and the late copy is a backfill that breaks correlation. The unlabelled disk is an unsummarized range and disk size is pages_per_range. Copying in order is CLUSTER.**

---

## 2. One Summary for Each Block Range

BRIN arrived in PostgreSQL 9.5. Creating one looks like any other index.

```sql
CREATE TABLE readings (
  id        bigint GENERATED ALWAYS AS IDENTITY,
  sensor_id int NOT NULL,
  read_at   timestamptz NOT NULL,
  temp_c    real NOT NULL
);

CREATE INDEX readings_brin ON readings USING brin (read_at);

CREATE EXTENSION pageinspect;
SELECT pagesperrange FROM brin_metapage_info(get_raw_page('readings_brin', 0));
 pagesperrange
---------------
           128

SELECT blknum, value FROM brin_page_items(get_raw_page('readings_brin', 2), 'readings_brin') LIMIT 3;
 blknum |                          value
--------+----------------------------------------------------------
      0 | {2025-01-01 00:00:03+05:30 .. 2025-01-01 14:30:24+05:30}
    128 | {2025-01-01 14:30:27+05:30 .. 2025-01-02 05:00:48+05:30}
    256 | {2025-01-02 05:00:51+05:30 .. 2025-01-02 19:31:12+05:30}
```

Index page 0 is a meta page and page 1 maps each range to its summary. The test table held 1 crore readings three seconds apart on PostgreSQL 17 with each index on read_at.

| Measure | B Tree | BRIN |
|---|---|---|
| Index size | 214 MB | 32 kB |
| Build time | 0.92 s | 0.22 s |
| WAL for 20 lakh more inserts | 271 MB | 145 MB against 149 MB with no index |

The table was 574 MB in 73,530 pages. A B tree keeps an entry per row while BRIN turned those pages into 575 summaries.

---

## 3. How a Query Uses the Summaries

BRIN cannot point at a row. It can only say which ranges might hold one.

![575 summaries in 4 index pages pick one range. A Bitmap Heap Scan reads its 128 pages and rechecks each row](../images/brin-index/scan.png)

*Every BRIN search is a bitmap of whole pages and a recheck.*

```plaintext
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
SELECT count(*), avg(temp_c) FROM readings
WHERE read_at >= '2025-06-10 09:00' AND read_at < '2025-06-10 10:00';

 Aggregate (actual rows=1 loops=1)
   Buffers: shared hit=10 read=128
   ->  Bitmap Heap Scan on readings (actual rows=1200 loops=1)
         Recheck Cond: ((read_at >= '2025-06-10 09:00:00+05:30') AND (read_at < '2025-06-10 10:00:00+05:30'))
         Rows Removed by Index Recheck: 16208
         Heap Blocks: lossy=128
         Buffers: shared hit=10 read=128
         ->  Bitmap Index Scan on readings_brin (actual rows=1280 loops=1)
               Index Cond: ((read_at >= '2025-06-10 09:00:00+05:30') AND (read_at < '2025-06-10 10:00:00+05:30'))
               Buffers: shared hit=10
```

- **Bitmap only.** `pg_index_has_property` says BRIN has no plain index scan so it never helps ORDER BY or UNIQUE. The Covering Index lesson noted it refuses INCLUDE too.
- **Lossy pages.** `Heap Blocks: lossy=128` means one whole range was read and its 16,208 rows outside the hour were dropped. That is the price of a tiny index.

| Query on 1 Crore Rows | Plan | Buffers |
|---|---|---|
| One hour with the B tree | Index Scan | 16 |
| One hour with BRIN | Bitmap Heap Scan removing 16,208 rows | 138 |
| One hour with no index | Seq Scan removing 99,98,800 rows | 73,530 |
| One timestamp with the B tree | Index Scan | 4 |
| One timestamp with BRIN | Bitmap Heap Scan removing 17,407 rows | 140 |

So BRIN costs about 9 times a B tree for an hour yet over 500 times less than a full scan. For one row it is the wrong tool.

---

## 4. Correlation Decides Everything

A summary helps only when its range is narrow. That happens when values grow in the order rows sit on disk.

```sql
SELECT attname, correlation FROM pg_stats
WHERE tablename = 'readings' AND attname IN ('read_at', 'sensor_id');

  attname  |  correlation
-----------+---------------
 sensor_id | -0.0030899805
 read_at   |             1
```

A correlation near 1 or minus 1 suits BRIN. With sensor_id near 0 every range holds sensors 1 to 400 and nothing is skipped. Good fits are append only tables keyed by created_at or a growing id.

These ran on a copy of the 1 crore row table.

| Event | Correlation | Pages for One Hour |
|---|---|---|
| Fresh load in time order | 1 | 128 |
| An UPDATE of 40 sensors moves 10 percent of rows to new pages | 0.83 | 499 |
| New rows fill the slots VACUUM freed in old pages | 0.67 | 22,515 |
| CLUSTER through a B tree | 1 | 128 |

An UPDATE writes the new row version wherever there is room. VACUUM frees old slots and later inserts drop December rows into January pages. Summaries never shrink either so deleting rows does not narrow a range.

![Pages 1152 to 1159 cover 15 minutes in clean order and two days after the late upload so noon reads 312 pages and not 32](../images/brin-index/order.png)

*Late rows widen a range and every query near it pays.*

A backfill of 5 lakh old rows onto 20 lakh shows that correlation can mislead.

| Backfill Order | Correlation | Pages for One Hour |
|---|---|---|
| Sorted by read_at | 0.04 | 308 |
| One sensor at a time | 0.03 | 3,252 |

Correlation is one number for the whole table and fell both times. Only the second load made ranges wide and Heap Blocks in EXPLAIN shows it.

```sql
CLUSTER readings USING readings_brin;
ERROR:  cannot cluster on index "readings_brin" because access method does not support clustering

CREATE INDEX readings_time_bt ON readings (read_at);
CLUSTER readings USING readings_time_bt;
DROP INDEX readings_time_bt;

SELECT brin_desummarize_range('readings_brin', 0);
SELECT brin_summarize_range('readings_brin', 0);
```

CLUSTER rewrites the table under an ACCESS EXCLUSIVE lock as the Clustered Index lesson showed. The last two lines retighten one range in place.

> **Golden Rule**
> 
> Use BRIN only where values follow the insert order and protect that order. Load late data sorted and remove old data in whole chunks rather than scattered deletes.

---

## 5. Tuning pages_per_range

Smaller ranges mean more summaries and fewer wasted pages. Here is the same one hour query.

```sql
CREATE INDEX readings_brin_32 ON readings USING brin (read_at) WITH (pages_per_range = 32);
```

| Range Size | Index Size | Heap Pages Read | Rows Removed by Recheck |
|---|---|---|---|
| 16 | 168 kB | 32 | 3,152 |
| 32 | 88 kB | 32 | 3,152 |
| 64 | 48 kB | 64 | 7,504 |
| 128 | 32 kB | 128 | 16,208 |
| 256 | 24 kB | 256 | 33,616 |

The hour spans about 9 pages so below 32 the index only grew. Size ranges so a typical query touches a few of them. No range size can fix scattered rows.

---

## 6. Summarizing New Ranges

An insert into a summarized range widens its summary at once. A fresh range at the end of the table has no summary and every query must read it.

```sql
SELECT brin_summarize_new_values('readings_brin');
 brin_summarize_new_values
---------------------------
                        25

ALTER INDEX readings_brin SET (autosummarize = on);
```

- **The cost of waiting.** With 25 fresh ranges a one hour query read 3,283 pages. After the function it read 128.
- **VACUUM.** It summarizes new ranges except the last one still filling.
- **autosummarize.** It stays off until you turn it on. Then autovacuum summarizes a range once inserts reach the next. A test summarized 14 of 15 ranges in the next autovacuum round against 1 without it.

---

## 7. Operator Classes

The operator class decides what a summary holds. Every class below exists on PostgreSQL 17.

| Class | Summary per Range | Use It For |
|---|---|---|
| minmax | Lowest and highest value | Timestamps and ids that grow with inserts. The default for most types |
| inclusion | One value that covers all such as a box around every box | Range types and box and inet. The default for those three |
| minmax_multi | Several small intervals | Added in PostgreSQL 14 for mostly ordered data with a few outliers |
| bloom | A bloom filter of hashed values | Added in PostgreSQL 14 for equality on values with no order |

```sql
CREATE INDEX ON readings USING brin (read_at timestamptz_minmax_multi_ops);
CREATE INDEX ON readings USING brin (device_code text_bloom_ops);
CREATE INDEX ON slots    USING brin (during);
```

In a test with refilled slots minmax_multi read 256 pages where minmax read 7,808.

---

## 8. BRIN Against B Tree Against Partitioning

All three come up for huge time series tables.

| Point | B Tree | BRIN | Partitioning |
|---|---|---|---|
| Size on 1 crore rows | 214 MB | 32 kB | No index of its own |
| One exact row | 4 buffers | 140 buffers | Needs an index inside |
| One hour | 16 buffers | 138 buffers | Skips other partitions |
| Needs physical order | No | Yes | No |
| Removing old months | Slow DELETE | Slow DELETE that breaks order | DROP or DETACH one partition |

![Out of order values or single row lookups lead to a B tree. Ranges lead to BRIN or to monthly partitions with BRIN inside](../images/brin-index/choose.png)

*A quick way to pick between the three.*

Many teams use monthly partitions with BRIN or a small B tree inside each. The Table Partitioning lesson in Module 10 covers that design.

- **MySQL and SQLite**: Neither has BRIN. An InnoDB primary key led by time gives cheap range scans.
- **ClickHouse and Oracle**: ClickHouse minmax data skipping indexes and Oracle zone maps keep min and max per block of rows.

---

## 9. A Real Story: Nine Days of Buffered Readings

Pavagada in Tumakuru district of Karnataka hosts one of the largest solar parks in the world.

Chandrika Shettar's company operates 21 plants there for their owners. Its 1,500 inverters send one reading a minute each so inverter_readings gains 21.6 lakh rows a day. Developer Kishore Ballal runs an hourly rollup over it on PostgreSQL 17.

By June the table held 95 crore rows in 63 GB and its time column B tree had reached 20 GB. After a disk alarm Kishore swapped it for a BRIN of about 2 MB and each rollup read 6 ranges.

In August a storm cut the fibre to three plants for nine days. Their 180 inverters then uploaded 23 lakh buffered readings in four hours file by file beside live rows. Charts for any hour in those nine days went from 0.2 seconds to 6 seconds and rerunning 216 rollups took three hours.

![180 inverters cut off by a storm uploaded 23 lakh readings beside live rows so 175 ranges spanned nine days and each hour read 181](../images/brin-index/story.png)

*How one upload made a tiny index read thirty times more.*

Chandrika asked for the B tree back. Kishore asked for two days.

> 💡 **Step by Step**
> 
> - EXPLAIN on an hour from 6 August showed 181 lossy ranges and 27 lakh rows removed by the recheck. A normal hour read 6 ranges.
> - pg_stats still showed correlation above 0.99 since 23 lakh rows are a sliver of 95 crore. brin_page_items showed 175 ranges from that night each spanning 3 to 12 August.
> - On a Sunday night pg_repack rewrote the table ordered by read_at with only short locks.
> - The ingest API now sends readings older than 30 minutes to late_readings and a nightly job inserts them sorted by read_at.
> - He turned on autosummarize because insert driven autovacuum waits for new rows equal to 20 percent of a table. Here that meant 19 crore rows.
> - He planned monthly partitions for the next financial year.

Each hour from those days read 6 ranges again and the 216 rollups took 6 minutes. A two day outage in September went through late_readings and its hours read 7 ranges.

---

## 10. Build a BRIN in Plain JavaScript

SQLite has no BRIN so this demo builds one over 2,00,000 readings in pages of 100 rows with one summary per 8 pages. It counts pages for a noon hour before and after a shuffled late upload.

The code needs Node.js 18 or newer because it uses only plain JavaScript. No packages are needed.

```js
const INVERTERS = 50;
const MINUTES = 4000;
const ROWS_PER_PAGE = 100;
const PAGES_PER_RANGE = 8;
const OFFLINE = { from: 41, to: 50, until: 2880 };
const fmt = (n) => n.toLocaleString("en-IN");
const pad = (n) => String(n).padStart(2, "0");
const at = (m) => `Jul ${1 + Math.floor(m / 1440)} ${pad(Math.floor((m % 1440) / 60))}:${pad(m % 60)}`;

const live = [];
for (let m = 0; m < MINUTES; m++) {
  for (let inv = 1; inv <= INVERTERS; inv++) live.push({ m, inv });
}

let seed = 2026;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const shuffle = (list) => {
  for (let i = list.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1));
    [list[i], list[j]] = [list[j], list[i]];
  }
  return list;
};

const isLate = (r) => r.inv >= OFFLINE.from && r.inv <= OFFLINE.to && r.m < OFFLINE.until;
const buffered = shuffle(live.filter(isLate));
const arrived = [];
for (const r of live) {
  if (r.m === OFFLINE.until && r.inv === 1) arrived.push(...buffered);
  if (!isLate(r)) arrived.push(r);
}

const pagesOf = (rows) => Array.from({ length: Math.ceil(rows.length / ROWS_PER_PAGE) }, (_, p) => rows.slice(p * ROWS_PER_PAGE, (p + 1) * ROWS_PER_PAGE));

const buildBrin = (pages, perRange) => {
  const ranges = [];
  for (let start = 0; start < pages.length; start += perRange) {
    let min = Infinity;
    let max = -Infinity;
    for (const page of pages.slice(start, start + perRange)) for (const r of page) {
      if (r.m < min) min = r.m;
      if (r.m > max) max = r.m;
    }
    ranges.push({ start, end: Math.min(start + perRange, pages.length), min, max });
  }
  return ranges;
};

const query = (pages, brin, from, to) => {
  let hit = 0;
  let read = 0;
  let checked = 0;
  let found = 0;
  for (const range of brin) {
    if (range.max < from || range.min >= to) continue;
    hit++;
    for (let p = range.start; p < range.end; p++) {
      read++;
      for (const r of pages[p]) {
        checked++;
        if (r.m >= from && r.m < to) found++;
      }
    }
  }
  return { hit, read, checked, removed: checked - found, found };
};

const correlation = (rows) => {
  const n = rows.length;
  let sx = 0;
  let sy = 0;
  let sxy = 0;
  let sxx = 0;
  let syy = 0;
  rows.forEach((r, i) => {
    sx += i;
    sy += r.m;
    sxy += i * r.m;
    sxx += i * i;
    syy += r.m * r.m;
  });
  return ((n * sxy - sx * sy) / Math.sqrt((n * sxx - sx * sx) * (n * syy - sy * sy))).toFixed(3);
};

const NOON = [720, 780];
const LATER = [3600, 3660];
const show = (label, q) => console.log(`  ${label.padEnd(19)} ranges ${String(q.hit).padStart(2)}  pages ${String(q.read).padStart(3)}  rechecked ${fmt(q.checked).padStart(6)}  removed ${fmt(q.removed).padStart(6)}  found ${fmt(q.found)}`);

const cleanPages = pagesOf(live);
const cleanBrin = buildBrin(cleanPages, PAGES_PER_RANGE);
const btree = live.map((r, pos) => [r.m, pos]).sort((a, b) => a[0] - b[0] || a[1] - b[1]);

console.log(`1. ${fmt(live.length)} readings from ${INVERTERS} inverters, ${at(0)} to ${at(MINUTES - 1)}`);
console.log(`  table: ${fmt(cleanPages.length)} pages of ${ROWS_PER_PAGE} rows`);
console.log(`  B tree style index: ${fmt(btree.length)} entries, one per row`);
console.log(`  BRIN with ${PAGES_PER_RANGE} pages per range: ${fmt(cleanBrin.length)} summaries, ${fmt(btree.length / cleanBrin.length)} times fewer`);
for (const r of cleanBrin.slice(0, 3)) console.log(`    pages ${String(r.start).padStart(4)} to ${String(r.end - 1).padStart(4)}  min ${at(r.min)}  max ${at(r.max)}`);
console.log(`  correlation of read time with row position: ${correlation(live)}`);

console.log(`\n2. Readings from ${at(NOON[0])} to ${at(NOON[1])} with clean order`);
show("BRIN", query(cleanPages, cleanBrin, ...NOON));
const lo = btree.findIndex((e) => e[0] >= NOON[0]);
const hi = btree.findIndex((e) => e[0] >= NOON[1]);
const btreePages = new Set(btree.slice(lo, hi).map((e) => Math.floor(e[1] / ROWS_PER_PAGE)));
console.log(`  B tree style index  finds ${fmt(hi - lo)} rows on ${btreePages.size} pages`);
console.log(`  full scan           pages ${fmt(cleanPages.length)}  rows checked ${fmt(live.length)}`);

const latePages = pagesOf(arrived);
const lateBrin = buildBrin(latePages, PAGES_PER_RANGE);
const wide = lateBrin.filter((r) => r.max - r.min > 600);
console.log(`\n3. Inverters ${OFFLINE.from} to ${OFFLINE.to} were offline until ${at(OFFLINE.until)} and then sent ${fmt(buffered.length)} rows shuffled`);
console.log(`  same rows and same ${fmt(latePages.length)} pages, ${wide.length} ranges now span more than 10 hours`);
const sample = wide[0];
console.log(`    pages ${String(sample.start).padStart(4)} to ${String(sample.end - 1).padStart(4)}  min ${at(sample.min)}  max ${at(sample.max)}`);
console.log(`  correlation of read time with row position: ${correlation(arrived)}`);
show("noon BRIN", query(latePages, lateBrin, ...NOON));
show(`${at(LATER[0])} BRIN`, query(latePages, lateBrin, ...LATER));
const sorted = [...arrived].sort((a, b) => a.m - b.m || a.inv - b.inv);
const sortedPages = pagesOf(sorted);
show("noon after re sort", query(sortedPages, buildBrin(sortedPages, PAGES_PER_RANGE), ...NOON));

console.log(`\n4. Pages per range against index size for the noon hour`);
console.log("  per range  summaries  clean pages read  late pages read");
for (const per of [1, 2, 4, 8, 16, 32, 64]) {
  const c = query(cleanPages, buildBrin(cleanPages, per), ...NOON);
  const l = query(latePages, buildBrin(latePages, per), ...NOON);
  console.log(`  ${String(per).padStart(9)}  ${fmt(Math.ceil(cleanPages.length / per)).padStart(9)}  ${String(c.read).padStart(16)}  ${String(l.read).padStart(15)}`);
}
```

Save the file as brin_index.mjs and run `node brin_index.mjs` in a terminal.

```plaintext
1. 2,00,000 readings from 50 inverters, Jul 1 00:00 to Jul 3 18:39
  table: 2,000 pages of 100 rows
  B tree style index: 2,00,000 entries, one per row
  BRIN with 8 pages per range: 250 summaries, 800 times fewer
    pages    0 to    7  min Jul 1 00:00  max Jul 1 00:15
    pages    8 to   15  min Jul 1 00:16  max Jul 1 00:31
    pages   16 to   23  min Jul 1 00:32  max Jul 1 00:47
  correlation of read time with row position: 1.000

2. Readings from Jul 1 12:00 to Jul 1 13:00 with clean order
  BRIN                ranges  4  pages  32  rechecked  3,200  removed    200  found 3,000
  B tree style index  finds 3,000 rows on 30 pages
  full scan           pages 2,000  rows checked 2,00,000

3. Inverters 41 to 50 were offline until Jul 3 00:00 and then sent 28,800 rows shuffled
  same rows and same 2,000 pages, 36 ranges now span more than 10 hours
    pages 1152 to 1159  min Jul 1 00:02  max Jul 2 23:59
  correlation of read time with row position: 0.866
  noon BRIN           ranges 39  pages 312  rechecked 31,200  removed 28,200  found 3,000
  Jul 3 12:00 BRIN    ranges  4  pages  32  rechecked  3,200  removed    200  found 3,000
  noon after re sort  ranges  4  pages  32  rechecked  3,200  removed    200  found 3,000

4. Pages per range against index size for the noon hour
  per range  summaries  clean pages read  late pages read
          1      2,000                30              312
          2      1,000                30              312
          4        500                32              312
          8        250                32              312
         16        125                48              320
         32         63                64              320
         64         32               128              384
```

Here is what each part of the code does.

1. **live and arrived.** The same rows in time order and in arrival order where inverters 41 to 50 send their first 48 hours of readings late and shuffled.
2. **buildBrin.** Keeps the lowest and highest minute of each range.
3. **query.** Skips ranges whose min and max miss the window and rechecks every row in the rest.
4. **btree.** Sorted minute and position pairs as a stand in B tree.
5. **correlation.** Compares row position with read time like pg_stats.

Notice that 250 summaries did the work of 2,00,000 entries and read 32 pages against 30 for the B tree. The late upload widened 36 ranges so noon read 312 pages while Jul 3 noon still read 32. One page ranges read 312 too because shuffled pages always match. Sorting fixed it like CLUSTER.

Try these changes yourself.

1. Upload the buffered rows sorted by minute and count noon pages.
2. Scatter late rows into random slots across the table and measure Jul 3 noon.
3. Add a summarized flag so ranges appended after the build are always read.

---

## 11. Common Mistakes

These show up on big tables that looked perfect for BRIN.

- Putting BRIN on a column with no physical order such as sensor_id or status.
- Trusting pg_stats correlation alone after a backfill.
- Loading late data one device at a time into a live table.
- Deleting old rows and letting fresh rows fill the holes.
- Leaving autosummarize off on a table that grows by lakhs of rows a day.

---

## 12. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What does a BRIN index store? | One summary per block range of table pages such as the min and max. |
| Why does every BRIN plan show a recheck? | Matches are whole pages so every row on them is tested again. |
| When does BRIN fail? | When values do not follow physical order so ranges overlap. |
| How do new ranges get summarized? | VACUUM or autosummarize or brin_summarize_new_values. |
| BRIN or partitioning for a huge log table? | Partitions to drop old data fast and BRIN inside each for time ranges. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- BRIN keeps one summary per block range of 128 pages unless told otherwise.
- It is kilobytes where a B tree is gigabytes.
- Every search is a lossy bitmap and a recheck of whole pages.
- It needs values that follow physical order such as append only time series.
- Scattered updates and refilled holes and unsorted backfills widen ranges. CLUSTER restores order.
- Summarize new ranges with autosummarize and pick another operator class when minmax does not fit.

The next lesson **Trigram Index** breaks text into three letter pieces so LIKE and fuzzy searches can use an index.
