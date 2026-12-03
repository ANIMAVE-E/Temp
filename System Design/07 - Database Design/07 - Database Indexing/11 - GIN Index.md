# GIN Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/gin-index

A B tree keeps one entry for each row. That fails for a listing with five tags or a JSON document with twelve keys where you ask whether a row holds some element. GIN stands for Generalized Inverted Index. Every element gets an entry listing the rows that hold it.

![Three tagged rows become four GIN keys with row id lists while a B tree on id has three entries](../images/gin-index/overview.png)

*Each tag of a row becomes its own entry.*

This lesson covers how GIN is built and what it serves. It compares the two jsonb operator classes and a whole document GIN with an expression B tree. Then come the recheck and the pending list and the limits of GIN. A nursery marketplace in Kadiyam and a JavaScript inverted index close it.

---

## 1. Understanding the Words

These words appear in the PostgreSQL docs and in query plans.

| Term | Meaning |
|---|---|
| Key | One element of a value such as an array item or a jsonb key or a lexeme |
| Entry tree | The B tree over all distinct keys |
| Posting list | A compressed list of row ids beside a short key |
| Posting tree | A B tree of row ids for a common key |
| Pending list | Unsorted new entries waiting to be merged |
| Operator class | The rules that turn a value into keys |

> 💡 **Think of It Like This**
> 
> Think about the thick railway timetable book sold at station bookstalls. The front pages list each train once. At the back every station is listed with the numbers of all trains that stop there. A halt gets one line while a junction fills half a page.
> 
> For trains that stop at both your home town and your college town you keep the numbers common to two lines. For either town you merge them. A train with thirty stops sits on thirty lines. New trains come on a pasted slip until the next edition. A line does not say whether the train runs on Sundays so you open its page.
> 
> **The front pages are the table and the station index is GIN. Each station is a key and its line is a posting list or a posting tree at a junction. Both towns is containment and either town is overlap. The slip is the pending list and the new edition is the merge. Opening the train's page is the recheck.**

---

## 2. One Row Becomes Many Entries

A B tree on a column holds one entry per row. A GIN on the same rows holds an entry for each element of each row.

![An entry tree of keys whose leaves hold posting lists or posting trees beside a pending list](../images/gin-index/structure.png)

*The parts inside a GIN index.*

| Point | B Tree | GIN |
|---|---|---|
| Entries per row | One | Five tags give five |
| Good at | Equality and ranges and ORDER BY | Contains and overlaps and key exists |
| Scan types | Index Scan and Index Only Scan and bitmap | Bitmap only |

Part 1 of the demo gave 20,000 B tree entries on id and 71,039 tag entries under 18 keys. Long lists compress well so on PostgreSQL 17 a GIN on the tags of 5,00,000 listings took 3.3 MB beside an 11 MB primary key.

---

## 3. What GIN Serves

Each data type brings an operator class that decides its keys and operators.

| Type and Operator Class | Keys | Operators Served |
|---|---|---|
| Arrays with array_ops | Each element | `@> <@ && =` |
| jsonb with jsonb_ops | Each key and each value | `@> ? ?\| ?& @? @@` |
| jsonb with jsonb_path_ops | A hash of each value with its path | `@> @? @@` |
| tsvector with tsvector_ops | Each lexeme | `@@` with a tsquery |

```sql
CREATE INDEX listings_tags  ON listings USING gin (tags);
CREATE INDEX listings_attrs ON listings USING gin (attrs);

SELECT id FROM listings WHERE tags @> ARRAY['pet safe', 'low light'];
SELECT id FROM listings WHERE tags && ARRAY['bonsai', 'rare'];
SELECT id FROM listings WHERE tags <@ ARRAY['indoor', 'pet safe', 'low light', 'fern'];
SELECT id FROM listings WHERE attrs @> '{"colour": "blue", "sun": "shade"}';
SELECT id FROM listings WHERE attrs ? 'grafted_on';
SELECT id FROM listings WHERE attrs ?| ARRAY['grafted_on', 'fragrance'];
SELECT id FROM listings WHERE attrs ?& ARRAY['grafted_on', 'fragrance'];
SELECT id FROM listings WHERE attrs @? '$.colour ? (@ == "blue")';
SELECT id FROM listings WHERE attrs @@ '$.colour == "blue"';
```

All nine got a Bitmap Index Scan on 5,00,000 rows. `'bonsai' = ANY (tags)` got a Seq Scan because GIN serves operators and not that form. A jsonpath range like `@? '$.height_ft ? (@ > 5)'` scanned too.

The Searching lesson of the API Design course already put a tsvector under GIN for full text search. The Trigram Index lesson ending this module puts GIN on three letter pieces of text.

---

## 4. jsonb_ops and jsonb_path_ops

The default jsonb_ops makes a key for every key and every value. The path class stores one hash per value together with the path to it.

![jsonb_ops keeps keys and values apart while jsonb_path_ops keeps smaller and sharper path hashes](../images/gin-index/entries.png)

*One document seen by the two operator classes.*

```sql
CREATE INDEX listings_attrs_ops  ON listings USING gin (attrs);
CREATE INDEX listings_attrs_path ON listings USING gin (attrs jsonb_path_ops);
```

| On 5,00,000 Listings | jsonb_ops | jsonb_path_ops |
|---|---|---|
| Size and build time | 11 MB in 950 ms | 8.3 MB in 303 ms |
| Index buffers for colour blue and sun shade | 329 | 65 |
| colour shade which no row has | 1,66,667 candidates all removed by recheck | 0 candidates and 4 buffers |
| `attrs ? 'grafted_on'` | Bitmap Index Scan | Seq Scan even with enable_seqscan off |

Every row has the key colour and a third have shade under sun so jsonb_ops made those candidates. The path class hashed colour with shade and found nothing. Hashes can collide so it rechecks too.

- **Pick jsonb_ops**: Filters ask whether a key exists or query shapes are still unknown.
- **Pick jsonb_path_ops**: Every query is containment or jsonpath equality and size matters.

---

## 5. A Whole Document GIN or One Key

The Expression Index lesson indexed one key inside a document and pointed here for the rest.

```sql
CREATE INDEX listings_colour ON listings ((attrs->>'colour'));

SELECT id FROM listings WHERE attrs->>'colour' = 'blue';
SELECT id FROM listings WHERE attrs @> '{"colour": "blue"}';
```

With both present the first query used the B tree and the second used GIN. Neither serves the other form. The B tree took 3.3 MB for one key and the GIN 11 MB for all keys.

- **Expression B Tree**: One or two known keys filtered with equals or ranges or sorted on. It is small and can back UNIQUE.
- **GIN on the Whole Column**: Many keys that differ by product type. One index serves any key but costs size and write speed.

---

## 6. Always a Bitmap Scan With a Recheck

GIN never hands back rows one at a time. It builds a bitmap of row ids and the table is read in page order.

```plaintext
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM listings WHERE tags @> ARRAY['pet safe', 'low light'];

 Bitmap Heap Scan on listings (actual rows=6536 loops=1)
   Recheck Cond: (tags @> '{"pet safe","low light"}'::text[])
   Heap Blocks: exact=5555
   ->  Bitmap Index Scan on listings_tags (actual rows=6536 loops=1)
         Index Cond: (tags @> '{"pet safe","low light"}'::text[])
```

`pg_index_has_property` said no to index_scan and yes to bitmap_scan. So there is no Index Only Scan. Recheck Cond appears on every bitmap plan and Rows Removed by Index Recheck shows real extras.

- **Is contained by on arrays.** The index finds rows sharing some element. Tags inside four allowed values removed 2,87,582 candidates and returned 0.
- **Phrase search.** GIN stores no word positions so `water <-> plant` rechecked 400 candidates and kept none.
- **A small work_mem.** A bitmap that does not fit keeps whole pages. At 64 kB the containment plan showed lossy heap blocks.

---

## 7. The Write Cost and the Pending List

A new row adds a single entry to a B tree but one per element to a GIN. Placing each in the entry tree at once is slow so GIN buffers them.

![New keys join a pending list that every search reads until a merge](../images/gin-index/pending.png)

*How fastupdate buffers and merges new keys.*

fastupdate is on unless you turn it off. VACUUM and autovacuum's analyze and `gin_clean_pending_list()` merge the pending list in bulk. So does the insert that pushes it past `gin_pending_list_limit` which starts at 4 MB.

```sql
SHOW gin_pending_list_limit;
 4MB

SELECT pending_pages, pending_tuples FROM pgstatginindex('listings_tags');

ALTER INDEX listings_tags SET (gin_pending_list_limit = 1024);
ALTER INDEX listings_tags SET (fastupdate = off);
SELECT gin_clean_pending_list('listings_tags');
```

pgstatginindex comes from pgstattuple. These ran with autovacuum off.

| Test | Result |
|---|---|
| 1,00,000 rows in one INSERT | 101 ms with no GIN and 570 ms with two GIN indexes and 2,381 ms with fastupdate off |
| 10,000 inserts | 84 pending pages and a search read 126 index buffers instead of 52 |
| 30,000 inserts then 20,000 more | 327 pending pages then a merge past 4 MB left 30 |
| 2,00,000 inserts at a 64 MB limit | 2,174 pending pages and a count took 31 ms against 3 ms after a merge |

- **Updates count too.** An UPDATE that is not HOT gives the row a new address so every GIN gets every key again. Changing stock inside attrs put 2,000 rows into the tags list too. With stock in its own column and fillfactor 90 the updates were HOT and both lists stayed empty.
- **Searches pay.** A big limit makes inserts cheap but slows every search and the one merging insert.
- **Turning it off.** The docs suggest it when steady response times matter more than write speed. Old pending pages stay until VACUUM.

> **Golden Rule**
> 
> Keep fast changing numbers such as stock and price out of any column under GIN. Leave the pending limit near 4 MB and let autovacuum or a job merge it.

---

## 8. Array Columns or a Junction Table

Many to Many Relationships answered all of these tags with GROUP BY on a junction table and First Normal Form allowed a list column when items need no data of their own.

- **Array With GIN**: Tags are plain labels read with the row. One index answers all or any with no join but a rename rewrites many rows.
- **Junction Table**: Each tag needs a foreign key or a rank or a date. Two B tree indexes serve both directions.

---

## 9. Where GIN Stops

GIN answers whether a row holds some elements. It knows nothing about their order.

- **No order and no ranges.** The can_order property is off and ORDER BY with a GIN filter added a Sort.
- **No UNIQUE and no INCLUDE.** PostgreSQL refused both for access method gin.
- **No plain scalars.** Integers need the btree_gin extension before `(nursery_id, tags)` can share one GIN.

MySQL has no GIN but its docs describe two related tools. SQLite has neither and a json_each filter reads every row.

```sql
CREATE TABLE listings (
  id    BIGINT PRIMARY KEY,
  name  VARCHAR(200) NOT NULL,
  attrs JSON NOT NULL,
  INDEX tags_mv ((CAST(attrs->'$.tags' AS CHAR(40) ARRAY))),
  FULLTEXT INDEX name_ft (name)
);

SELECT id FROM listings WHERE 'pet safe' MEMBER OF (attrs->'$.tags');
SELECT id FROM listings WHERE JSON_CONTAINS(attrs->'$.tags', '["pet safe", "low light"]');
SELECT id FROM listings WHERE JSON_OVERLAPS(attrs->'$.tags', '["rare", "gift pack"]');
SELECT id FROM listings WHERE MATCH(name) AGAINST('jasmine');
```

- **Multi valued index.** Since 8.0.17 InnoDB indexes each element of a JSON array for MEMBER OF and JSON_CONTAINS and JSON_OVERLAPS.
- **FULLTEXT index.** An inverted index on text columns read through MATCH and AGAINST.
- **No whole document index.** Other keys need a functional index on one path.

---

## 10. A Real Story: The Van Mahotsav Week Slowdown

Kadiyam near Rajamahendravaram sits on the Godavari and its roads are lined with nurseries that send saplings across India by truck.

Veerraju Mullapudi grew up in his family's nursery there. His startup lets about 1,100 nurseries sell plants to housing societies and home gardeners. Developer Sahithi Indukuri runs it on PostgreSQL 17. Its 24 lakh listings carry a tags array and an attrs jsonb because a mango sapling and a fern share few fields.

Filters used a GIN on tags and a GIN on attrs with jsonb_path_ops picked for size. Stock and price sat inside attrs. A year earlier someone had raised the pending limit to 64 MB on both indexes to speed up a nightly import.

In the first week of July 2026 Van Mahotsav plantation drives pushed stock changes to about 20,000 an hour. Filter p95 climbed from 70 ms each morning to about 400 ms by evening. Twice one order hung for about 6 seconds. A new filter for grafted plants took 1.8 seconds.

![Stock changes inside attrs filled two big pending lists and slowed searches and orders](../images/gin-index/story.png)

*Why the filter page slowed through each day.*

Veerraju asked for a bigger server. Sahithi asked for two nights first.

> 💡 **Step by Step**
> 
> - EXPLAIN with BUFFERS showed the Bitmap Index Scan reading about 9,000 buffers for 40 rows. pgstatginindex reported 7,900 pending pages on attrs.
> - Each stock change was not HOT so it entered about 30 keys into the two lists.
> - She moved stock and price_paise into integer columns with fillfactor 90 and rewrote the table one night. 96 percent of stock updates became HOT.
> - She reset both indexes to the 4 MB limit and ended the nightly import with `gin_clean_pending_list`.
> - The grafted filter plan showed `Filter: (attrs ? 'grafted_on')` under a Seq Scan. She rebuilt the attrs index CONCURRENTLY as jsonb_ops at 840 MB beside 610 MB before.

The pending lists now stay under 300 pages. Filter p95 holds near 60 ms all day and the grafted filter takes 25 ms. No order has waited on a merge since because stock changes no longer touch either index.

---

## 11. Build an Inverted Index in JavaScript

SQLite has no GIN so this demo builds one in plain JavaScript over 20,000 nursery listings. It counts comparisons against a full scan and adds a pending list.

The code needs Node.js 18 or newer because it uses only plain JavaScript. No packages are needed.

```js
const SPECIES = [
  ["Areca palm", ["indoor", "air purifying", "pet safe"], "partial", null],
  ["Snake plant", ["indoor", "low light", "air purifying", "drought hardy"], "shade", null],
  ["Spider plant", ["indoor", "low light", "pet safe", "air purifying"], "shade", null],
  ["Boston fern", ["indoor", "low light", "pet safe"], "shade", null],
  ["Money plant", ["indoor", "low light", "climber"], "shade", null],
  ["ZZ plant", ["indoor", "low light", "drought hardy"], "shade", null],
  ["Tulsi", ["outdoor", "medicinal", "fragrant"], "full", null],
  ["Hibiscus", ["outdoor", "flowering"], "full", ["red", "yellow", "pink", "white"]],
  ["Mogra", ["outdoor", "flowering", "fragrant"], "full", ["white"]],
  ["Bougainvillea", ["outdoor", "flowering", "drought hardy", "hedge"], "full", ["pink", "orange", "white", "purple"]],
  ["Mango", ["outdoor", "fruit"], "full", null, ["Kurukkan", "Olour"]],
  ["Lemon", ["outdoor", "fruit"], "full", null, ["Rangpur lime", "Rough lemon"]],
  ["Neem", ["outdoor", "shade tree", "medicinal"], "full", null],
  ["Ixora", ["outdoor", "flowering", "hedge"], "partial", ["red", "orange", "yellow", "pink"]],
  ["Aloe vera", ["indoor", "succulent", "medicinal", "drought hardy"], "full", null],
  ["Champa", ["outdoor", "flowering", "fragrant"], "full", ["white", "pink", "yellow"]],
];
const POTS = ["white", "black", "terracotta"];

const makeListing = (id) => {
  const [species, base, sun, flowers, rootstocks] = SPECIES[(id * 7) % SPECIES.length];
  const tags = [...base];
  const attrs = { sun, height_ft: 1 + (id % 6) };
  if (id % 3 === 0) attrs.pot = POTS[(id / 3) % 3];
  else attrs.bag_inch = 6 + 2 * (id % 4);
  if (flowers) attrs.flower = flowers[Math.floor(id / 16) % flowers.length];
  if (rootstocks && id % 2 === 0) {
    tags.push("grafted");
    attrs.grafted_on = rootstocks[Math.floor(id / 32) % 2];
  }
  if (base.includes("fragrant")) attrs.fragrance = id % 5 === 0 ? "strong" : "mild";
  if (id % 6 === 0) tags.push("gift pack");
  if (id % 4 === 0) tags.push("bulk pack");
  if (id % 97 === 0) tags.push("rare");
  return { id, species, tags, attrs };
};

const ROWS = 20000;
const rows = Array.from({ length: ROWS }, (_, i) => makeListing(i + 1));
const byId = new Map(rows.map((r) => [r.id, r]));

const tagEntries = (r) => r.tags;
const keyValueEntries = (r) => [...Object.keys(r.attrs).map((k) => `key ${k}`), ...Object.values(r.attrs).map((v) => `value ${v}`)];
const pathEntries = (r) => Object.entries(r.attrs).map(([k, v]) => `${k}=${v}`);

const build = (list, entriesOf) => {
  const index = new Map();
  for (const r of list) for (const e of entriesOf(r)) {
    if (!index.has(e)) index.set(e, []);
    index.get(e).push(r.id);
  }
  return index;
};
const totalEntries = (index) => [...index.values()].reduce((n, ids) => n + ids.length, 0);

const tagIndex = build(rows, tagEntries);
const kvIndex = build(rows, keyValueEntries);
const pathIndex = build(rows, pathEntries);

let steps = 0;
const intersect = (a, b) => {
  const out = [];
  let i = 0;
  let j = 0;
  while (i < a.length && j < b.length) {
    steps++;
    if (a[i] === b[j]) {
      out.push(a[i]);
      i++;
      j++;
    } else if (a[i] < b[j]) i++;
    else j++;
  }
  return out;
};
const union = (a, b) => {
  const out = [];
  let i = 0;
  let j = 0;
  while (i < a.length && j < b.length) {
    steps++;
    if (a[i] === b[j]) {
      out.push(a[i]);
      i++;
      j++;
    } else if (a[i] < b[j]) out.push(a[i++]);
    else out.push(b[j++]);
  }
  return out.concat(a.slice(i), b.slice(j));
};
const hasTag = (r, tag) => {
  for (const t of r.tags) {
    steps++;
    if (t === tag) return true;
  }
  return false;
};
const show = (ids) => `${ids.slice(0, 6).join(" ")}${ids.length > 6 ? " ..." : ""}`;

const sample = byId.get(63);
console.log(`1. ${ROWS} listings become index entries`);
console.log(`  listing 63 ${sample.species}`);
console.log(`    tags  ${sample.tags.join(" | ")}`);
console.log(`    attrs ${JSON.stringify(sample.attrs)}`);
console.log(`    tags index      ${tagEntries(sample).length} entries  ${tagEntries(sample).join(" | ")}`);
console.log(`    key value index ${keyValueEntries(sample).length} entries  ${keyValueEntries(sample).join(" | ")}`);
console.log(`    path index      ${pathEntries(sample).length} entries  ${pathEntries(sample).join(" | ")}`);
console.log(`  B tree on id        ${ROWS} entries for ${ROWS} rows`);
for (const [name, index] of [["tags index", tagIndex], ["key value index", kvIndex], ["path index", pathIndex]]) {
  const sizes = [...index.entries()].sort((x, y) => y[1].length - x[1].length);
  const [longKey, longIds] = sizes[0];
  const [shortKey, shortIds] = sizes[sizes.length - 1];
  console.log(`  ${name.padEnd(19)} ${totalEntries(index)} entries under ${index.size} keys  longest ${longKey} ${longIds.length}  shortest ${shortKey} ${shortIds.length}`);
}

console.log("\n2. Containment: tags @> pet safe and low light and air purifying");
const want = ["pet safe", "low light", "air purifying"];
const lists = want.map((t) => tagIndex.get(t)).sort((a, b) => a.length - b.length);
console.log(`  posting list sizes ${want.map((t) => `${t} ${tagIndex.get(t).length}`).join("  ")}`);
steps = 0;
const both = lists.slice(1).reduce((acc, l) => intersect(acc, l), lists[0]);
const indexSteps = steps;
steps = 0;
const scanned = rows.filter((r) => want.every((t) => hasTag(r, t))).map((r) => r.id);
console.log(`  index: ${both.length} rows after ${indexSteps} comparisons  ${show(both)}`);
console.log(`  scan:  ${scanned.length} rows after reading ${ROWS} rows and ${steps} comparisons`);
console.log(`  same answer: ${both.join() === scanned.join()}`);

console.log("\n3. Overlap: tags && rare or gift pack");
steps = 0;
const either = union(tagIndex.get("rare"), tagIndex.get("gift pack"));
const unionSteps = steps;
steps = 0;
const scannedEither = rows.filter((r) => hasTag(r, "rare") || hasTag(r, "gift pack")).map((r) => r.id);
console.log(`  posting list sizes rare ${tagIndex.get("rare").length}  gift pack ${tagIndex.get("gift pack").length}`);
console.log(`  index: ${either.length} rows after ${unionSteps} comparisons  ${show(either)}`);
console.log(`  scan:  ${scannedEither.length} rows after reading ${ROWS} rows and ${steps} comparisons`);

console.log("\n4. Key exists and a lossy match in the two JSON indexes");
const grafted = kvIndex.get("key grafted_on");
const scanGrafted = rows.filter((r) => "grafted_on" in r.attrs).length;
console.log(`  attrs ? grafted_on with the key value index: ${grafted.length} rows from one posting list`);
console.log(`  attrs ? grafted_on with the path index: no entry holds a key alone so all ${ROWS} rows are read to find ${scanGrafted}`);
const candidates = intersect(kvIndex.get("key flower"), kvIndex.get("value white"));
const exact = candidates.filter((id) => byId.get(id).attrs.flower === "white");
const falseHit = byId.get(candidates.find((id) => byId.get(id).attrs.flower !== "white"));
console.log(`  attrs @> {"flower":"white"} with the key value index: ${candidates.length} candidates and recheck keeps ${exact.length}`);
console.log(`    a false candidate ${falseHit.id} ${falseHit.species} ${JSON.stringify(falseHit.attrs)}`);
console.log(`  attrs @> {"flower":"white"} with the path index: ${pathIndex.get("flower=white").length} candidates and recheck keeps ${pathIndex.get("flower=white").filter((id) => byId.get(id).attrs.flower === "white").length}`);

console.log("\n5. A pending list for new rows");
const LIMIT = 6000;
let pending = [];
const mainEntries = () => totalEntries(tagIndex);
const merge = () => {
  const moved = pending.length;
  pending.sort((x, y) => (x[0] < y[0] ? -1 : x[0] > y[0] ? 1 : x[1] - y[1]));
  for (const [tag, id] of pending) {
    if (!tagIndex.has(tag)) tagIndex.set(tag, []);
    tagIndex.get(tag).push(id);
  }
  pending = [];
  return moved;
};
const insertRow = (r) => {
  byId.set(r.id, r);
  for (const t of tagEntries(r)) pending.push([t, r.id]);
  if (pending.length > LIMIT) {
    const moved = merge();
    console.log(`  row ${r.id} pushed the list past ${LIMIT} entries so this one insert merged all ${moved}`);
  }
};
const searchWithPending = (tags) => {
  steps = 0;
  const lists2 = tags.map((t) => tagIndex.get(t)).sort((a, b) => a.length - b.length);
  const fromMain = lists2.slice(1).reduce((acc, l) => intersect(acc, l), lists2[0]);
  const seen = new Map();
  for (const [tag, id] of pending) {
    steps++;
    if (tags.includes(tag)) seen.set(id, (seen.get(id) ?? 0) + 1);
  }
  const fromPending = [...seen].filter(([, n]) => n === tags.length).map(([id]) => id);
  return { rows: fromMain.length + fromPending.length, fresh: fromPending.length, steps };
};
console.log(`  before: main index ${mainEntries()} entries and pending list ${pending.length}`);
let nextId = ROWS + 1;
for (let k = 0; k < 1200; k++) insertRow(makeListing(nextId++));
let q = searchWithPending(want);
console.log(`  after 1200 new rows: main index ${mainEntries()} entries and pending list ${pending.length}`);
console.log(`    search finds ${q.rows} rows (${q.fresh} new) after ${q.steps} comparisons with every pending entry read`);
for (let k = 0; k < 600; k++) insertRow(makeListing(nextId++));
console.log(`  after 600 more rows: main index ${mainEntries()} entries and pending list ${pending.length}`);
const moved = merge();
q = searchWithPending(want);
console.log(`  vacuum merged ${moved} entries: main index ${mainEntries()} entries and pending list ${pending.length}`);
console.log(`    search finds ${q.rows} rows (${q.fresh} from pending) after ${q.steps} comparisons`);
```

Save the file as gin_index.mjs and run `node gin_index.mjs` in a terminal.

```plaintext
1. 20000 listings become index entries
  listing 63 Bougainvillea
    tags  outdoor | flowering | drought hardy | hedge
    attrs {"sun":"full","height_ft":4,"pot":"white","flower":"purple"}
    tags index      4 entries  outdoor | flowering | drought hardy | hedge
    key value index 8 entries  key sun | key height_ft | key pot | key flower | value full | value 4 | value white | value purple
    path index      4 entries  sun=full | height_ft=4 | pot=white | flower=purple
  B tree on id        20000 entries for 20000 rows
  tags index          71039 entries under 18 keys  longest outdoor 11250  shortest rare 206
  key value index     142500 entries under 31 keys  longest key sun 20000  shortest value purple 312
  path index          71250 entries under 26 keys  longest sun=full 11250  shortest flower=purple 312

2. Containment: tags @> pet safe and low light and air purifying
  posting list sizes pet safe 3750  low light 6250  air purifying 3750
  index: 1250 rows after 12499 comparisons  14 30 46 62 78 94 ...
  scan:  1250 rows after reading 20000 rows and 86859 comparisons
  same answer: true

3. Overlap: tags && rare or gift pack
  posting list sizes rare 206  gift pack 3333
  index: 3505 rows after 3502 comparisons  6 12 18 24 30 36 ...
  scan:  3505 rows after reading 20000 rows and 139495 comparisons

4. Key exists and a lossy match in the two JSON indexes
  attrs ? grafted_on with the key value index: 1250 rows from one posting list
  attrs ? grafted_on with the path index: no entry holds a key alone so all 20000 rows are read to find 1250
  attrs @> {"flower":"white"} with the key value index: 2639 candidates and recheck keeps 2291
    a false candidate 27 Ixora {"sun":"partial","height_ft":4,"pot":"white","flower":"orange"}
  attrs @> {"flower":"white"} with the path index: 2291 candidates and recheck keeps 2291

5. A pending list for new rows
  before: main index 71039 entries and pending list 0
  after 1200 new rows: main index 71039 entries and pending list 4262
    search finds 1325 rows (75 new) after 16761 comparisons with every pending entry read
  row 21690 pushed the list past 6000 entries so this one insert merged all 6002
  after 600 more rows: main index 77041 entries and pending list 391
  vacuum merged 391 entries: main index 77432 entries and pending list 0
    search finds 1362 rows (0 from pending) after 13621 comparisons
```

Here is what each part of the code does.

1. **build.** Appends each row id to the posting list of each of its entries so lists stay sorted.
2. **The entry functions.** The key value index copies jsonb_ops and the path index skips the hash.
3. **intersect and union.** Walk two sorted lists with two pointers and count comparisons.
4. **insertRow and merge.** New entries wait in an unsorted pending list that is merged past 6,000 entries or on vacuum.

Notice that containment made 12,499 comparisons against 86,859 for the scan. A white pot made listing 27 a false candidate in the key value index only. Row 21690 paid for a whole merge.

Try these changes yourself.

1. Search for indoor and low light and see which list the intersection starts from.
2. Lower LIMIT to 1,000 and count how many inserts pay for a merge.
3. Add `attrs ? 'fragrance'` to both JSON indexes and compare the work.

---

## 12. Common Mistakes

Watch for these in filter pages.

- Writing `'x' = ANY (tags)` and expecting the GIN to help.
- Choosing jsonb_path_ops and later adding key exists filters.
- Keeping stock or counters inside a jsonb column under GIN.
- Raising the pending limit for imports and forgetting the search cost.

---

## 13. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a GIN index? | An inverted index where each element points at the rows that hold it. |
| How does it differ from a B tree? | A B tree has one entry per row and serves order and ranges. GIN has many and serves containment. |
| jsonb_ops or jsonb_path_ops? | The path class is smaller and faster for containment but cannot answer key exists. |
| Why does a GIN plan show Recheck Cond? | GIN runs only as a bitmap scan and may return extra candidates. |
| Why can updates hurt a table with GIN? | An update that is not HOT enters every key of the row into every GIN again. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- GIN keeps an entry per element with a posting list or posting tree of row ids.
- It serves arrays and jsonb and tsvector through their own operators.
- jsonb_path_ops is smaller and sharper for containment but has no key exists.
- An expression B tree fits one known key and GIN fits many varied keys.
- Plans are always bitmap scans with a recheck.
- The pending list buys cheap writes so keep it small and keep hot numbers out.

The next lesson **GiST Index** turns to ranges and shapes and nearest match searches.
