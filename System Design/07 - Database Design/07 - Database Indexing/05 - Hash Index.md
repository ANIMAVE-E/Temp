# Hash Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/hash-index

The last lesson showed a B tree that keeps keys in sorted order. A hash index gives that order up. A hash function turns each key into a number and the number picks a bucket. An equality lookup goes straight to one bucket so its average cost stays flat from a lakh rows to crores. Nothing that needs order can use it.

![A tender link is hashed to a 4 byte code whose low bits pick one bucket. The row is fetched to compare the link and ranges and sorting get no help](../images/hash-index/overview.png)

*One hash and one bucket for any equality lookup.*

This lesson covers buckets and collisions and how PostgreSQL splits buckets as the index grows. It lists the queries a hash index cannot serve and the facts for four engines with a fair comparison against the B tree. A tender alert service in Balaghat and a JavaScript hash index close it.

---

## 1. Understanding the Words

These words come up whenever hashing meets storage.

| Term | Meaning |
|---|---|
| Hash function | Turns a key of any length into a fixed size number |
| Hash code | That number. PostgreSQL uses 32 bits or 4 bytes |
| Bucket | A numbered slot for every entry whose code maps to it |
| Overflow page | An extra page chained to a full bucket page |
| Collision | Two keys in one bucket or sharing one code |
| Bucket split | Adding a bucket and moving part of an older bucket into it |
| Lossy scan | A code match that must be rechecked against the row |

> 💡 **Think of It Like This**
> 
> Think about a busy medical shop taking home delivery orders by phone. Each order slip goes on one of ten nail spikes picked by the last digit of the customer's mobile number.
> 
> When a customer calls the boy at the counter checks one spike. If the owner wants every order taken between 10 and 11 he must go through all ten spikes because slips are spread by phone number.
> 
> A full spike gets a second spike beside it. In the festival rush the owner adds spike 10 and moves only the slips from spike 0 whose numbers end in 10 or 30 or 50 or 70 or 90.
> 
> **The mobile number is the key and the last digit rule is the hash function. Spikes are buckets and slips sharing one are collisions. The extra spike is an overflow page and adding spike 10 is a bucket split. Walking all ten spikes for one hour of orders is why ranges get no help.**

---

## 2. From Key to Bucket

The index keeps only the hash code of each key and a pointer to its row.

- **Same input and same code.** No memory and no randomness so a lookup lands where the insert did.
- **Even spread.** Links that differ in one digit land in unrelated buckets.
- **Low bits pick the bucket.** With 8 buckets the lowest 3 bits decide. In the demo tender 412301 hashes to 9e626fbe which ends in binary 110 so it goes to bucket 6.

```sql
CREATE INDEX tender_links_url_hash ON tender_links USING hash (url);

SELECT id FROM tender_links
WHERE url = 'https://etenders.example.gov.in/nicgep/app?page=TenderView&tid=2026_PWD_412317_1';
```

The work depends on how many entries share a bucket and not on table size. That is why equality costs O(1) on average. A B tree reads one page per level which is 3 or 4 pages with the top levels cached.

---

## 3. Collisions and Overflow Pages

A collision is two keys meeting in one place. There are two kinds.

- **Same bucket.** Buckets are far fewer than codes so many codes share each one. This is normal.
- **Same code.** Two different links can produce one 32 bit code. The demo found 142 such pairs among 10 lakh links. PostgreSQL stores only the code so it rechecks every match against the row and calls hash scans lossy.

![Bucket 4 has a full page and an overflow page with 2 more codes while bucket 5 is full and bucket 10 holds one code](../images/hash-index/buckets.png)

*Overflow pages hang off full buckets in the demo.*

A lookup must read the whole overflow chain. Repeated values share one code so they all land in one bucket and splitting cannot spread them. PostgreSQL calls hash indexes most suitable for unique or nearly unique data.

> **Golden Rule**
> 
> Put a hash index only on a column whose values are unique or nearly unique.

---

## 4. How Buckets Split as the Index Grows

A hash table that never grows ends up with long chains. There are two ways to grow.

- **Double everything.** Many in memory hash maps allocate twice the buckets and rehash every entry at once. One unlucky insert pays for the whole move.
- **Split one bucket at a time.** PostgreSQL adds a bucket when the average entries per bucket pass a target from the fill factor which defaults to 75 percent. The new bucket takes part of exactly one older bucket. This is the linear hashing idea.

![Entry 25 pushes 8 buckets past an average of 3. Bucket 0 is next in line and new bucket 8 takes 2 of its 3 entries while buckets 1 to 7 stay untouched](../images/hash-index/split.png)

*Part 4 of the demo grows from 8 buckets to 12.*

The bucket that splits is the next in a fixed order and not the one that overflowed. In the demo buckets 4 and 6 and 7 kept their overflow pages. Four splits moved 5 entries where doubling would have moved 12 in one insert.

On PostgreSQL 17 an empty hash index started with 4 buckets and had 326 after 1,00,000 inserts. Splits run inside inserts so the documentation says hash indexes may not suit tables that grow very fast.

---

## 5. What a Hash Index Cannot Serve

A hash index answers one question. Is there a row whose value equals this one?

![Equality on one link or an IN list or a join or an EXCLUDE constraint can use a hash index. Ranges and sorting and prefixes and UNIQUE and multi column keys need a B tree](../images/hash-index/query-shapes.png)

*Equality is the only shape it serves.*

- **No ranges or ORDER BY.** Tender 412310 and tender 412311 get unrelated codes so a range has nowhere to start and rows come out unsorted.
- **No prefix LIKE or MIN or MAX.** A prefix matches many full values and the smallest value could sit in any bucket.
- **No multi column prefix.** SQL Server allows a hash on two columns but builds one code from both so a lookup on the first column alone cannot use it. PostgreSQL refuses multi column hash indexes. The Composite Index lesson covers column order.
- **No index only scans.** The value is not stored so every match visits the table.

Here are plans from PostgreSQL 17 when url has only a hash index.

```sql
EXPLAIN (COSTS OFF) SELECT id FROM tender_links WHERE url = 'https://etenders...412317_1';

 Index Scan using tender_links_url_hash on tender_links
   Index Cond: (url = 'https://etenders...412317_1'::text)

EXPLAIN (COSTS OFF) SELECT id, url FROM tender_links
WHERE url > 'https://etenders...412300' ORDER BY url LIMIT 1000;

 Limit
   ->  Gather Merge
         Workers Planned: 2
         ->  Sort
               Sort Key: url
               ->  Parallel Seq Scan on tender_links
                     Filter: (url > 'https://etenders...412300'::text)

EXPLAIN (COSTS OFF) SELECT min(url) FROM tender_links;

 Finalize Aggregate
   ->  Gather
         Workers Planned: 2
         ->  Partial Aggregate
               ->  Parallel Seq Scan on tender_links
```

Only the equality uses the index. A prefix LIKE also read the whole table and turning off sequential scans changed nothing.

---

## 6. Engine by Engine

Support differs a lot between databases.

- **PostgreSQL**: USING hash builds one. It has been WAL logged and crash safe since version 10. Single column only and never UNIQUE.
- **MySQL**: InnoDB has no hash index you can make and builds a B tree if you write USING HASH. The MEMORY engine supports HASH.
- **SQLite**: No hash index type. Every table and index is a B tree.
- **SQL Server**: Hash indexes exist only on memory optimized tables with a BUCKET_COUNT you choose.

Before version 10 PostgreSQL did not WAL log hash indexes. A crash could leave them needing REINDEX and replicas never saw their changes so the documentation discouraged them.

```sql
CREATE UNIQUE INDEX tender_links_url_uq ON tender_links USING hash (url);
ERROR:  access method "hash" does not support unique indexes

CREATE INDEX tender_links_url_day ON tender_links USING hash (url, found_on);
ERROR:  access method "hash" does not support multicolumn indexes

ALTER TABLE tender_links
  ADD CONSTRAINT tender_links_url_once EXCLUDE USING hash (url WITH =);
```

The exclusion constraint is backed by a hash index and refuses a second equal url. Inserts that skip duplicates must name it with `ON CONFLICT ON CONSTRAINT tender_links_url_once DO NOTHING` or use a bare `ON CONFLICT DO NOTHING`. A column list in ON CONFLICT and DO UPDATE both fail.

InnoDB builds its adaptive hash index by itself for often searched B tree pages. You can only switch it off or on and MySQL 8.4 ships with it off.

```sql
CREATE TABLE dbo.tender_seen (
  id  BIGINT        NOT NULL PRIMARY KEY NONCLUSTERED,
  url NVARCHAR(400) NOT NULL,
  INDEX ix_tender_seen_url HASH (url) WITH (BUCKET_COUNT = 4000000)
) WITH (MEMORY_OPTIMIZED = ON, DURABILITY = SCHEMA_AND_DATA);
```

SQL Server rounds the count up to a power of two so 40,00,000 becomes 41,94,304. Microsoft suggests one to two times the distinct values and the count stays fixed until you rebuild the index.

---

## 7. Hash or B Tree: A Fair Comparison

Measurements from PostgreSQL 17 with 10 lakh rows settle most arguments.

| Measure | B Tree | Hash |
|---|---|---|
| Index on an 80 character link | 109 MB | 32 MB |
| Pages touched by one lookup on that link | 4 index pages and the row | Metapage and bucket and the row |
| Index on a bigint id | 21 MB | 32 MB |
| Ranges and ORDER BY and prefix LIKE | Yes | No |
| UNIQUE and multi column | Yes | No |

Hash wins on long keys because it stores 4 bytes instead of the value and loses on short ones. The top B tree levels sit in memory so the real gain comes when only the smaller index fits in memory.

- **Pick a Hash Index When**: The column is long and unique like a URL or a token and every query on it uses equals. You run PostgreSQL 10 or newer.
- **Keep the B Tree When**: Any query sorts or ranges or matches a prefix. You need UNIQUE or a multi column key. The key is short like an integer or a date.

One B tree serves every query shape and every constraint so it stays the default choice.

Key value stores such as Redis keep their whole keyspace in an in memory hash table. A hash join builds a throwaway hash table for one query and the Join Algorithms lesson in Module 8 covers it.

> **Golden Rule**
> 
> Start every index as a B tree. Switch to hash only for a long unique column used only with equals and measure before and after.

---

## 8. A Real Story: Every Link Seen Once

Balaghat lies in the Wainganga valley of Madhya Pradesh and is known for its manganese mines.

Sonali Bisen runs a tender alert service there for about 2,600 contractors across central India. Developer Shailesh Pardhi built its crawler on PostgreSQL 16.

Every 15 minutes the crawler reads 1,100 tender portals and checks about 90,000 links with `SELECT id FROM tender_links WHERE url = $1`. A UNIQUE constraint on url kept duplicates out. By March 2026 the table held 3.2 crore links of about 80 characters. Its B tree had reached 3.5 GB beside a 3.8 GB table on a server with 8 GB of memory.

In March departments rush out tenders before the financial year closes. A crawl round that took 6 minutes in January took 38 and alerts reached contractors over an hour late.

![Rounds took 38 minutes while a 3.5 GB B tree served 90,000 link checks each round. Then a 1 GB hash exclusion constraint brought them back to 7](../images/hash-index/story.png)

*This long key was only ever compared with equals.*

Shailesh started with the plans.

> 💡 **Step by Step**
> 
> - `EXPLAIN (ANALYZE, BUFFERS)` showed 5 pages per lookup and most came from disk.
> - Every query on url used equals except a nightly checker that paged with `WHERE url > $1 ORDER BY url`. He moved it to page by id.
> - At 2 AM he paused the crawler and added `EXCLUDE USING hash (url WITH =)` as tender_links_url_once. Then he dropped the old UNIQUE constraint.
> - The insert changed from `ON CONFLICT (url)` to `ON CONFLICT ON CONSTRAINT tender_links_url_once` because a column list only matches unique indexes.
> - Sonali asked for hash on closing_date too. The closing this week screen uses BETWEEN so that column kept its B tree.

The new index came to about 1 GB. Rounds fell to 7 minutes that same week and alerts left within 20 minutes of a tender going live.

---

## 9. Build a Hash Index in JavaScript

SQLite has no hash index so this demo builds one in plain JavaScript with `FNV-1a` as the hash. It starts with 8 buckets of 4 slots and follows the PostgreSQL bucket mapping and split rule.

The code needs Node.js 18 or newer. No packages are needed.

```js
const SLOTS = 4;
const FILL_TARGET = 3;
const BASE = "https://etenders.example.gov.in/nicgep/app?page=TenderView&tid=2026_";
const linkFor = (dept, id) => `${BASE}${dept}_${id}_1`;
const urlFor = (id) => linkFor("PWD", id);
const fmt = (n) => n.toLocaleString("en-IN");

const fnv1a = (text) => {
  let h = 2166136261;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 16777619) >>> 0;
  return h;
};
const hex = (n) => n.toString(16).padStart(8, "0");

const table = [];
const index = { maxBucket: 7, lowMask: 7, highMask: 15, count: 0, moved: 0, buckets: Array.from({ length: 8 }, () => [[]]) };

const bucketOf = (code) => {
  const b = code & index.highMask;
  return b > index.maxBucket ? code & index.lowMask : b;
};

const place = (bucket, entry) => {
  const chain = index.buckets[bucket];
  let page = chain[chain.length - 1];
  if (page.length === SLOTS) {
    page = [];
    chain.push(page);
  }
  page.push(entry);
};

const split = () => {
  const fresh = index.maxBucket + 1;
  const old = fresh & index.lowMask;
  index.maxBucket = fresh;
  if (fresh > index.highMask) {
    index.lowMask = index.highMask;
    index.highMask = fresh | index.lowMask;
  }
  const entries = index.buckets[old].flat();
  index.buckets[old] = [[]];
  index.buckets[fresh] = [[]];
  let moved = 0;
  for (const e of entries) {
    const b = bucketOf(e.code);
    if (b === fresh) moved++;
    place(b, e);
  }
  index.moved += moved;
  return { old, fresh, moved, of: entries.length };
};

const insert = (id) => {
  const url = urlFor(id);
  const row = table.push({ id, url }) - 1;
  const code = fnv1a(url);
  place(bucketOf(code), { code, row });
  index.count++;
  if (index.count > FILL_TARGET * (index.maxBucket + 1)) {
    const before = index.maxBucket + 1;
    const s = split();
    console.log(`  entry ${index.count} passes ${FILL_TARGET} per bucket: bucket ${s.old} splits into ${s.old} and ${s.fresh} and ${s.moved} of its ${s.of} entries move so ${before} buckets become ${index.maxBucket + 1}`);
  }
};

const showFill = () => {
  index.buckets.forEach((chain, b) => {
    const pages = chain.map((p) => `[${"#".repeat(p.length)}${".".repeat(SLOTS - p.length)}]`).join(" > ");
    console.log(`  bucket ${String(b).padStart(2)}  ${pages}`);
  });
  const overflow = index.buckets.reduce((s, c) => s + c.length - 1, 0);
  console.log(`  ${index.count} entries in ${index.buckets.length} buckets and ${overflow} overflow page${overflow === 1 ? "" : "s"}`);
};

const binarySearch = (sorted, target) => {
  let lo = 0;
  let hi = sorted.length;
  let steps = 0;
  while (lo < hi) {
    const mid = (lo + hi) >> 1;
    steps++;
    if (sorted[mid] < target) lo = mid + 1;
    else hi = mid;
  }
  return { at: lo, steps };
};

const lookup = (id) => {
  const url = urlFor(id);
  const code = fnv1a(url);
  const b = bucketOf(code);
  let codes = 0;
  let fetched = 0;
  let found = false;
  for (const page of index.buckets[b]) {
    for (const e of page) {
      codes++;
      if (e.code !== code) continue;
      fetched++;
      if (table[e.row].url === url) found = true;
    }
  }
  const pages = index.buckets[b].length;
  console.log(`  tender ${id}: hash ${hex(code)} picks bucket ${b}`);
  console.log(`    read ${pages} page${pages === 1 ? "" : "s"} and compared ${codes} codes and fetched ${fetched} row${fetched === 1 ? "" : "s"} so ${found ? "found" : "not found"}`);
  const sorted = table.map((r) => r.url).sort();
  const { at, steps } = binarySearch(sorted, url);
  console.log(`    sorted keys: binary search made ${steps} comparisons so ${sorted[at] === url ? "found" : "not found"}`);
};

console.log("1. A hash index with 8 buckets and 4 slots on each page");
console.log(`  each link is ${urlFor(412301).length} characters long`);
for (let id = 412301; id <= 412324; id++) insert(id);
for (const id of [412301, 412302, 412303]) {
  const code = fnv1a(urlFor(id));
  console.log(`  tender ${id}: FNV-1a gives ${hex(code)} and the low bits pick bucket ${bucketOf(code)}`);
}
showFill();

console.log("");
console.log("2. Equality lookups read one bucket");
lookup(412317);
lookup(412399);

console.log("");
console.log("3. A range has to visit every bucket");
const low = urlFor(412310);
const high = urlFor(412314);
let pagesRead = 0;
let rowsFetched = 0;
const hits = [];
const bucketOrder = [];
for (const chain of index.buckets) {
  for (const page of chain) {
    pagesRead++;
    for (const e of page) {
      rowsFetched++;
      const r = table[e.row];
      bucketOrder.push(r.id);
      if (r.url >= low && r.url <= high) hits.push(r.id);
    }
  }
}
console.log(`  tenders 412310 to 412314 through the hash index: read ${pagesRead} pages and fetched ${rowsFetched} rows to find ${hits.length}`);
const sorted = table.map((r) => r.url).sort();
const { at, steps } = binarySearch(sorted, low);
let walked = 0;
for (let i = at; i < sorted.length && sorted[i] <= high; i++) walked++;
console.log(`  the same range on sorted keys: ${steps} comparisons to the first key then ${walked} keys read in order`);
console.log(`  bucket order starts ${bucketOrder.slice(0, 6).join(" ")}`);
console.log(`  sorted order starts ${table.map((r) => r.id).sort((a, b) => a - b).slice(0, 6).join(" ")}`);
console.log(`  smallest link: the sorted keys read 1 key and the hash index checks all ${rowsFetched}`);

console.log("");
console.log("4. Growth splits one bucket at a time");
const first25 = Array.from({ length: 25 }, (_, i) => fnv1a(urlFor(412301 + i)));
const moveIfDoubled = first25.filter((code) => (code & 15) >= 8).length;
console.log(`  before: ${index.count} entries in ${index.buckets.length} buckets`);
for (let id = 412325; id <= 412336; id++) insert(id);
console.log(`  after: ${index.count} entries in ${index.buckets.length} buckets`);
showFill();
console.log(`  the 4 splits moved ${index.moved} entries in total`);
console.log(`  doubling from 8 to 16 buckets at entry 25 would rehash all 25 entries in one insert and move ${moveIfDoubled}`);

console.log("");
console.log("5. Different links can share one 32 bit code");
const seen = new Map();
let pairs = 0;
let example = null;
let made = 0;
for (const dept of ["PWD", "RES", "WRD", "PHE"]) {
  for (let id = 100000; id < 350000; id++) {
    const tid = `${dept}_${id}`;
    const code = fnv1a(linkFor(dept, id));
    const prev = seen.get(code);
    if (prev !== undefined) {
      pairs++;
      if (!example) example = [prev, tid, code];
    }
    seen.set(code, tid);
    made++;
  }
}
console.log(`  ${fmt(made)} links from 4 departments gave ${pairs} pairs of different links with the same code`);
console.log(`  ${example[0]} and ${example[1]} both hash to ${hex(example[2])} so the engine must recheck the row`);

console.log("");
console.log("6. Bytes per entry for 3.2 crore links");
const LINKS = 32000000;
const codeBytes = 4 * LINKS;
const urlBytes = 80 * LINKS;
console.log(`  hash code: 4 bytes times ${fmt(LINKS)} = ${fmt(codeBytes)} bytes or about ${fmt(codeBytes / 1e6)} MB`);
console.log(`  full link: 80 bytes times ${fmt(LINKS)} = ${fmt(urlBytes)} bytes or about ${fmt(urlBytes / 1e6)} MB`);
console.log(`  the key part is ${urlBytes / codeBytes} times smaller`);
console.log(`  with a 6 byte row pointer on each entry: ${4 + 6} bytes against ${80 + 6} bytes so ${((80 + 6) / (4 + 6)).toFixed(1)} times smaller`);
```

Save the file as hash_index.mjs and run `node hash_index.mjs` in a terminal.

```plaintext
1. A hash index with 8 buckets and 4 slots on each page
  each link is 80 characters long
  tender 412301: FNV-1a gives 9e626fbe and the low bits pick bucket 6
  tender 412302: FNV-1a gives a53b834f and the low bits pick bucket 7
  tender 412303: FNV-1a gives 48b35d34 and the low bits pick bucket 4
  bucket  0  [##..]
  bucket  1  [###.]
  bucket  2  [##..]
  bucket  3  [###.]
  bucket  4  [####]
  bucket  5  [##..]
  bucket  6  [####]
  bucket  7  [####]
  24 entries in 8 buckets and 0 overflow pages

2. Equality lookups read one bucket
  tender 412317: hash eff843fd picks bucket 5
    read 1 page and compared 2 codes and fetched 1 row so found
    sorted keys: binary search made 5 comparisons so found
  tender 412399: hash 9befbc4f picks bucket 7
    read 1 page and compared 4 codes and fetched 0 rows so not found
    sorted keys: binary search made 4 comparisons so not found

3. A range has to visit every bucket
  tenders 412310 to 412314 through the hash index: read 8 pages and fetched 24 rows to find 5
  the same range on sorted keys: 4 comparisons to the first key then 5 keys read in order
  bucket order starts 412307 412314 412308 412313 412322 412305
  sorted order starts 412301 412302 412303 412304 412305 412306
  smallest link: the sorted keys read 1 key and the hash index checks all 24

4. Growth splits one bucket at a time
  before: 24 entries in 8 buckets
  entry 25 passes 3 per bucket: bucket 0 splits into 0 and 8 and 2 of its 3 entries move so 8 buckets become 9
  entry 28 passes 3 per bucket: bucket 1 splits into 1 and 9 and 1 of its 3 entries move so 9 buckets become 10
  entry 31 passes 3 per bucket: bucket 2 splits into 2 and 10 and 1 of its 4 entries move so 10 buckets become 11
  entry 34 passes 3 per bucket: bucket 3 splits into 3 and 11 and 1 of its 4 entries move so 11 buckets become 12
  after: 36 entries in 12 buckets
  bucket  0  [#...]
  bucket  1  [##..]
  bucket  2  [###.]
  bucket  3  [###.]
  bucket  4  [####] > [##..]
  bucket  5  [####]
  bucket  6  [####] > [#...]
  bucket  7  [####] > [#...]
  bucket  8  [###.]
  bucket  9  [##..]
  bucket 10  [#...]
  bucket 11  [#...]
  36 entries in 12 buckets and 3 overflow pages
  the 4 splits moved 5 entries in total
  doubling from 8 to 16 buckets at entry 25 would rehash all 25 entries in one insert and move 12

5. Different links can share one 32 bit code
  10,00,000 links from 4 departments gave 142 pairs of different links with the same code
  RES_217209 and WRD_198020 both hash to eaba9cfd so the engine must recheck the row

6. Bytes per entry for 3.2 crore links
  hash code: 4 bytes times 3,20,00,000 = 12,80,00,000 bytes or about 128 MB
  full link: 80 bytes times 3,20,00,000 = 2,56,00,00,000 bytes or about 2,560 MB
  the key part is 20 times smaller
  with a 6 byte row pointer on each entry: 10 bytes against 86 bytes so 8.6 times smaller
```

Here is what each part of the code does.

1. **fnv1a.** Mixes each character into a fixed start with an XOR and a multiply.
2. **bucketOf.** Keeps the low bits and falls back to lowMask for a bucket not yet made.
3. **place.** Chains an overflow page when a bucket's last page is full.
4. **insert and split.** Split the next bucket in line once the average passes FILL_TARGET.
5. **lookup.** Reads one bucket chain and fetches a row only on a code match.
6. **The range loop.** Reads every page while binarySearch plays the B tree.

Each # is a used slot and each dot a free one. The range fetched all 24 rows to find 5 while the sorted keys needed 4 comparisons and 5 reads. Bucket order starts 412307 then 412314 so ORDER BY would still sort.

Part 6 shows key bytes shrinking 20 times. Real PostgreSQL adds headers and free space so the measured gap was 3.4 times.

Try these changes yourself.

1. Give every insert the same link and watch one bucket grow a chain that no split can shorten.
2. Make fnv1a return the length of the link and see all 24 entries land in one bucket.
3. Change FILL_TARGET to 2 and count the splits before entry 36.

---

## 10. Common Mistakes

These show up when teams first try hash indexes.

- Believing PostgreSQL hash indexes are unsafe. That was true only before version 10.
- Writing USING HASH on InnoDB and expecting a hash index.
- Putting a hash index on a column full of repeats such as a status.
- Switching a column to hash without checking every query that touches it.
- Choosing a tiny BUCKET_COUNT in SQL Server and living with long chains.

---

## 11. Interview Questions

Expect these in DBMS and backend rounds.

| Question | Short Answer |
|---|---|
| What does a hash index lookup cost? | O(1) on average for equality unless chains grow long. |
| Why can a hash index not serve a range? | Codes keep no order so neighbouring keys land in unrelated buckets. |
| What if two keys share a hash code? | They share a bucket and the engine rechecks the real value in the row. |
| How does a PostgreSQL hash index grow? | One bucket at a time in a fixed order like linear hashing. |
| Can a PostgreSQL hash index be UNIQUE? | No. An exclusion constraint using hash can refuse duplicates instead. |
| Does InnoDB support hash indexes? | Not ones you create. Its adaptive hash index is internal. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A hash function turns a key into a code and its low bits pick a bucket.
- Equality reads one bucket so its average cost stays constant.
- Overflow pages hold extra entries and a row recheck catches shared codes.
- PostgreSQL grows by splitting one bucket at a time in a fixed order.
- Ranges and ORDER BY and prefix LIKE and MIN or MAX need a B tree.
- PostgreSQL 10 made hash indexes crash safe and InnoDB and SQLite offer none you can build.

The next lesson **Composite Index** builds one index over several columns and shows why their order matters.
