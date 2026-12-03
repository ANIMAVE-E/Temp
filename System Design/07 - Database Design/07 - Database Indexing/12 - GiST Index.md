# GiST Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/gist-index

A B tree keeps values in one sorted line. That works for prices and dates. It fails for a charger on a map or a booking from 6 PM to 6:45 PM because no single order keeps nearby points together or tells whether two time spans cross. GiST stands for Generalized Search Tree. Every inner entry holds a bound such as a box or a range that covers everything below it.

![GiST serves map views and overlapping bookings and nearest chargers and clash refusals](../images/gist-index/overview.png)

*One tree of bounds answers four kinds of question.*

This lesson covers how a GiST search walks overlapping boxes and what it serves. It goes through ranges and nearest neighbour ordering and the exclusion constraint against double bookings. Then come lossy entries and GIN and B tree and other databases. An EV charging app in Panvel and an R*Tree demo close it.

---

## 1. Understanding the Words

These words show up in the PostgreSQL docs and in query plans.

| Term | Meaning |
|---|---|
| Bounding predicate | What an inner entry promises about everything below it |
| Penalty | How much a box must grow to take a new entry |
| Operator class | The functions that teach GiST one data type such as range_ops |
| Lossy entry | A stored entry that can match rows the real value does not |
| KNN search | The K nearest neighbours returned in order of distance |
| Exclusion constraint | A rule that no two rows may match under a list of operators |

> 💡 **Think of It Like This**
> 
> Think about the lost and found control room at the Kumbh Mela. The ground is split into sectors and each sector into blocks of camps. On the wall map every block is a rectangle around its camps and every sector a bigger rectangle around its blocks. Camps spill past old lines so rectangles overlap.
> 
> A boy goes missing near a ghat. The room radios every sector whose rectangle covers the spot and those sectors radio their blocks the same way. Two sectors may both answer. For the nearest help desk it checks the closest rectangle first and stops once every rectangle left is farther than a desk already found. A rectangle can cover the spot with no camp there so a volunteer walks over to look. A new camp joins the block whose rectangle grows least. The ghat desk turns away a group whose bathing slot overlaps another at that ghat.
> 
> **The wall map is the GiST index. Camps are leaf entries and each rectangle is the bounding predicate of an inner entry. Radioing every sector that covers the spot is a search down several branches. Checking the closest rectangle first is a KNN scan. The volunteer's walk is the recheck and the block that grows least is the insert penalty. The ghat desk is an exclusion constraint.**

---

## 2. A Tree of Covering Boxes

GiST pages look like B tree pages. The difference is what the keys mean.

- **Search.** Go down into every child whose bound may match. A B tree follows one path but GiST may follow several because sibling boxes overlap.
- **Insert.** A new value goes down the child with the smallest penalty and widens every box on the path.
- **Split.** A full page splits into two groups with small boxes. Every leaf stays at the same depth.

![Three of 18 root boxes cover a map view and lead to 14 leaf pages and 168 chargers](../images/gist-index/tree.png)

*Overlapping boxes send one search down three branches.*

Leaf entries hold the value or a compressed form of it beside a row pointer. For 2D data this is the R tree that Antonin Guttman published in 1984. GiST makes it a framework where an operator class supplies functions named consistent and union and penalty and picksplit.

---

## 3. What GiST Serves

Every type needs an operator class to join a GiST index. The first three rows ship with PostgreSQL.

| Type | Operator Class | Operators Served |
|---|---|---|
| point and box and circle and polygon | point_ops and box_ops and the like | `&& @> <@ <->` |
| int4range and daterange and tstzrange | range_ops | `&& @> <@ -\|- << >>` |
| tsvector | tsvector_ops | `@@` |
| Integers and text and timestamps | btree_gist extension | `= < >` and `<->` for numbers |

```sql
CREATE INDEX chargers_loc    ON chargers USING gist (loc);
CREATE INDEX bookings_during ON bookings USING gist (during);

SELECT id FROM chargers WHERE loc <@ box '((290,390),(310,410))';
SELECT id FROM chargers WHERE loc <@ circle '((300,400),5)';
SELECT id FROM bookings WHERE during && tstzrange('2026-08-14 18:00', '2026-08-14 18:15');
SELECT id FROM bookings WHERE during @> timestamptz '2026-08-14 18:05';
SELECT id FROM bookings WHERE during -|- tstzrange('2026-08-14 18:00', '2026-08-14 18:15');
```

Each query got a GiST plan on PostgreSQL 17. PostGIS from the Data Types lesson indexes its geometry and geography types with GiST. The Trigram Index lesson puts pg_trgm under GiST for fuzzy text.

---

## 4. Range Types and Overlap

A range holds a lower and an upper bound of integers or numerics or dates or timestamps in one value.

```sql
SELECT int4range(1, 5, '[]')               AS closed_ints,
       daterange('2026-08-14', '2026-08-16') AS two_nights,
       tstzrange('2026-08-14 18:00', '2026-08-14 18:45')
         &&  tstzrange('2026-08-14 18:45', '2026-08-14 19:30') AS overlaps,
       tstzrange('2026-08-14 18:00', '2026-08-14 18:45')
         -|- tstzrange('2026-08-14 18:45', '2026-08-14 19:30') AS adjacent;

 closed_ints |       two_nights        | overlaps | adjacent
-------------+-------------------------+----------+----------
 [1,6)       | [2026-08-14,2026-08-16) | f        | t
```

- **Half open bounds.** `[18:00, 18:45)` includes 18:00 and stops just before 18:45 so a slot that starts at 18:45 touches it without overlap. Integer and date ranges are stored this way so `[1,5]` becomes `[1,6)`.
- **The operators.** Overlap is `&&` and contains is `@>` and adjacent is `-|-`.

| On 5,00,000 Bookings | Plan | Buffers |
|---|---|---|
| A 15 minute window with GiST on during | Index Only Scan | 189 |
| The same window with no GiST | Seq Scan removing 4,80,000 rows | 5,155 |
| starts_at and ends_at with a B tree on starts_at | Index Scan removing 2,80,000 rows | About 22,000 |
| One charger and a slot on the two column GiST | Index Scan | 5 |

A B tree can bound only one end of an overlap so it walked every booking that began before the window closed. A GiST range entry knows both ends. Without charger_id in the query the two column exclusion index read 3,893 buffers because GiST leans on its first column.

---

## 5. Nearest Neighbour With the Distance Operator

`<->` returns the distance between two values. ORDER BY on it with a LIMIT asks for the closest rows first.

```sql
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
SELECT id FROM chargers ORDER BY loc <-> point '(300,400)' LIMIT 5;

 Limit (actual rows=5 loops=1)
   Buffers: shared hit=6 read=5
   ->  Index Scan using chargers_loc on chargers (actual rows=5 loops=1)
         Order By: (loc <-> '(300,400)'::point)
         Buffers: shared hit=6 read=5
```

![A queue takes the closest entry each time and opens pages or hands out chargers until five are out](../images/gist-index/knn.png)

*How GiST hands out rows nearest first.*

On 2,00,000 points the scan read 11 buffers against 1,670 for a Seq Scan and top N heapsort. A B tree cannot help. point has no B tree operator class and a B tree on x and y with a distance formula still scanned and sorted every row. The order depends on where the car stands so it cannot be stored ahead of time.

Built in point measures flat distance so latitude and longitude give degrees. PostGIS geography gives metres with the same operator.

---

## 6. Exclusion Constraints for Bookings

The Database Constraints lesson listed EXCLUDE and the Hash Index lesson used it with hash and equals. Overlap is where GiST earns its place.

```sql
CREATE TABLE slot_bookings (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  charger_id int NOT NULL,
  during     tstzrange NOT NULL,
  EXCLUDE USING gist (charger_id WITH =, during WITH &&)
);
ERROR:  data type integer has no default operator class for access method "gist"
HINT:  You must specify an operator class for the index or define a default operator class for the data type.
```

Plain integers have no GiST operator class for equals. The btree_gist extension adds classes for integers and text and timestamps and more.

```sql
CREATE EXTENSION btree_gist;

CREATE TABLE slot_bookings (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  charger_id int NOT NULL,
  during     tstzrange NOT NULL CHECK (NOT isempty(during)),
  status     text NOT NULL DEFAULT 'active',
  CONSTRAINT no_double_slot
    EXCLUDE USING gist (charger_id WITH =, during WITH &&)
    WHERE (status = 'active')
);

INSERT INTO slot_bookings (charger_id, during) VALUES (4117, '[2026-08-14 18:00, 2026-08-14 18:45)');
INSERT INTO slot_bookings (charger_id, during) VALUES (4117, '[2026-08-14 18:30, 2026-08-14 19:15)');
ERROR:  conflicting key value violates exclusion constraint "no_double_slot"
DETAIL:  Key (charger_id, during)=(4117, ["2026-08-14 18:30:00+05:30","2026-08-14 19:15:00+05:30"))
  conflicts with existing key (charger_id, during)=(4117, ["2026-08-14 18:00:00+05:30","2026-08-14 18:45:00+05:30")).
INSERT INTO slot_bookings (charger_id, during) VALUES (4117, '[2026-08-14 18:45, 2026-08-14 19:30)');
INSERT 0 1
```

![GiST looks for the same charger with an overlapping range then saves or raises 23P01 or waits](../images/gist-index/exclude.png)

*The index search behind every EXCLUDE check.*

- **The error code.** Catch SQLSTATE 23P01 and offer the next free slot.
- **Races.** A second session inserting an overlapping slot waited for the first to commit and then failed.
- **Partial rules.** `WHERE (status = 'active')` lets cancelled rows stay without blocking.
- **Empty and NULL ranges.** Both slip past the rule so keep NOT NULL and the isempty CHECK.

> **Golden Rule**
> 
> A rule that no two rows may overlap belongs in an EXCLUDE constraint. A check before the insert cannot see a booking another request has not committed.

---

## 7. Lossy Entries and Recheck

Some operator classes store less than the real value. Circles and polygons keep only a bounding box and a tsvector may keep a signature of hashed words.

```plaintext
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
SELECT count(*) FROM zones WHERE area && circle '((300,400),3)';

 Bitmap Heap Scan on zones (actual rows=27 loops=1)
   Recheck Cond: (area && '<(300,400),3>'::circle)
   Rows Removed by Index Recheck: 19
   ->  Bitmap Index Scan on zones_area (actual rows=46 loops=1)
         Index Cond: (area && '<(300,400),3>'::circle)
```

The boxes of 46 circles touched the query circle but only 27 circles did so 19 rows were read and dropped. Points and ranges are stored exactly and dropped nothing. Recheck Cond appears on every bitmap plan so read the Rows Removed line.

GiST can also index tsvector. In a PostgreSQL 17 test it beat GIN on size and insert speed only for long documents and a two word search removed 366 false rows. GIN stays the usual pick for text.

---

## 8. GiST Against GIN Against B Tree

Each index answers a different question. Pick by the operator in your WHERE or ORDER BY.

| Point | B Tree | GIN | GiST |
|---|---|---|---|
| Built for | Values in one sorted order | Elements inside a value | Shapes and ranges and distance |
| Typical operators | `= < > BETWEEN` | `@> && ? @@` | `&& @> <@ -\|- <->` |
| ORDER BY | Yes in both directions | No | Only distance with `<->` |
| UNIQUE | Yes | No | No |
| EXCLUDE | Equality only | No | Equality and overlap together |
| Index Only Scan | Yes | No | For points and ranges |

A UNIQUE GiST index failed with access method gist does not support unique indexes.

---

## 9. SP-GiST and Other Databases

SP-GiST is a close cousin. MySQL and SQLite have spatial trees but no range types or exclusion constraints.

- **SP-GiST**: Space partitioned trees whose parts never overlap such as quadtrees and kd trees for points and radix trees for text. It served the nearest search but takes one column.
- **GiST**: Overlapping bounds and many columns. Only GiST holds charger_id with during for the exclusion rule.

```sql
CREATE TABLE chargers (
  id  BIGINT PRIMARY KEY,
  loc POINT NOT NULL SRID 4326,
  SPATIAL INDEX (loc)
);

SELECT id FROM chargers WHERE MBRContains(@map_view, loc);
SELECT id FROM chargers WHERE ST_Contains(@map_view, loc);
```

- **MySQL.** InnoDB builds SPATIAL indexes as R trees on NOT NULL geometry columns and 8.0 uses them only when the column has an SRID. Nearest searches and overlap rules need your own SQL.
- **SQLite.** The R*Tree module is a virtual table of one to five dimensions and node:sqlite includes it. Its 32 bit floats round each min down and each max up so a box may match slightly more and never less.

---

## 10. A Real Story: Two Cars for One Slot

Panvel sits where the roads to Pune and Goa leave Mumbai.

Kaustubh Bhoir once spent two hours hunting for a working charger on the way to his Konkan village. His Panvel startup now lists about 20,000 public charging points across western India where drivers book a 30 or 45 minute slot. Developer Janhavi Mokal runs it on PostgreSQL 17 with PostGIS.

The booking API looked for clashing bookings on that charger and inserted the row when it found none. The nearby list measured the distance to all 20,000 chargers and sorted them on every map move.

In September 2026 Ganeshotsav sent thousands of Mumbai families to their villages by road. Bookings rose from about 3,000 a day to 14,000. On the first evening 37 drivers reached a highway charger held by another car for the same slot. The nearby list slowed from 40 ms to 1.4 seconds at p95 with database CPU at 100 percent.

![A two statement booking check let two drivers within 300 ms both see a free slot until EXCLUDE refused the second](../images/gist-index/story.png)

*Why the app sold one slot twice.*

Kaustubh wanted every booking approved by hand. Janhavi asked for one night.

> 💡 **Step by Step**
> 
> - Every clash in the logs was two bookings for one charger made within 300 ms. Each request had run its lookup before the other committed.
> - She added btree_gist and a generated tstzrange column named during built from starts_at and ends_at.
> - Her first ALTER failed with `could not create exclusion constraint` because 41 old pairs clashed. She marked the later booking of each pair as moved.
> - Next came `EXCLUDE USING gist (charger_id WITH =, during WITH &&) WHERE (status = 'active')` and a CHECK that starts_at comes first.
> - On SQLSTATE 23P01 the API now shows the next free slot and the nearest free charger.
> - The nearby list became `ORDER BY location <-> $1 LIMIT 5` on a GiST index and its plan turned into an Index Scan with Order By.

For the rest of the festival week the constraint refused 212 bookings and each of those drivers saw a free slot instead. No two cars have met at one slot since. The nearby list holds near 30 ms at p95 and CPU stays under 20 percent.

---

## 11. Build an R*Tree Search in SQLite

SQLite has no GiST but its R*Tree module is the same idea for boxes. This demo walks one for a map view and a nearest search and then a trigger plays the exclusion rule.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");

let seed = 914;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const spread = (r) => Math.round((rand() + rand() + rand() - 1.5) * r);

const CITIES = [
  [96000, 556000, 15000, 24],
  [118000, 540000, 10000, 8],
  [228000, 512000, 18000, 18],
  [182000, 652000, 14000, 8],
  [210000, 300000, 12000, 6],
  [150000, 160000, 14000, 8],
  [360000, 640000, 14000, 6],
  [420000, 420000, 12000, 4],
  [230000, 210000, 12000, 4],
  [110000, 340000, 10000, 4],
];
const WEIGHT = CITIES.reduce((n, c) => n + c[3], 0);
const ROWS = 20000;

db.exec(`
  CREATE VIRTUAL TABLE chargers USING rtree(id, min_x, max_x, min_y, max_y);
  CREATE TABLE chargers_plain (id INTEGER PRIMARY KEY, x INTEGER NOT NULL, y INTEGER NOT NULL);
`);
const putTree = db.prepare("INSERT INTO chargers VALUES (?, ?, ?, ?, ?)");
const putPlain = db.prepare("INSERT INTO chargers_plain VALUES (?, ?, ?)");
db.exec("BEGIN");
for (let id = 1; id <= ROWS; id++) {
  let x;
  let y;
  if (id % 5 === 0) {
    x = Math.floor(rand() * 600000);
    y = Math.floor(rand() * 800000);
  } else {
    let pick = rand() * WEIGHT;
    const city = CITIES.find((c) => (pick -= c[3]) < 0) ?? CITIES[0];
    x = Math.min(599999, Math.max(0, city[0] + spread(city[2])));
    y = Math.min(799999, Math.max(0, city[1] + spread(city[2])));
  }
  putTree.run(id, x, x, y, y);
  putPlain.run(id, x, y);
}
db.exec("COMMIT");

const readNode = db.prepare("SELECT rtreenode(2, data) AS cells FROM chargers_node WHERE nodeno = ?");
const node = (no) => [...readNode.get(no).cells.matchAll(/\{([^}]+)\}/g)].map((m) => m[1].split(" ").map(Number));
const height = db.prepare("SELECT rtreedepth(data) AS d FROM chargers_node WHERE nodeno = 1").get().d;
const levelNames = ["leaf", "inner", "root"];

const counts = [0, 0, 0];
const countLevels = (no, h) => {
  counts[h]++;
  if (h > 0) for (const [child] of node(no)) countLevels(child, h - 1);
};
countLevels(1, height);
const km = (m) => (m / 1000).toFixed(1);
const pageCount = (name) => db.prepare("SELECT count(*) AS n FROM dbstat WHERE name = ?").get(name).n;

console.log(`1. ${ROWS} chargers in an R*Tree`);
console.log(`  levels ${height + 1}  nodes ${counts[2] + counts[1] + counts[0]}  root ${counts[2]}  inner ${counts[1]}  leaf ${counts[0]}`);
console.log(`  each inner entry is a box that covers every charger below it`);

const VIEW = { x1: 115000, x2: 121000, y1: 538000, y2: 542000 };
console.log(`\n2. Map view x ${km(VIEW.x1)} to ${km(VIEW.x2)} km and y ${km(VIEW.y1)} to ${km(VIEW.y2)} km`);
const inView = db.prepare("SELECT id FROM chargers WHERE min_x >= ? AND max_x <= ? AND min_y >= ? AND max_y <= ? ORDER BY id").all(VIEW.x1, VIEW.x2, VIEW.y1, VIEW.y2).map((r) => r.id);
const visited = [0, 0, 0];
const touchedRoot = [];
let checked = 0;
const found = [];
const walk = (no, h) => {
  visited[h]++;
  for (const [id, x1, x2, y1, y2] of node(no)) {
    checked++;
    const touches = x2 >= VIEW.x1 && x1 <= VIEW.x2 && y2 >= VIEW.y1 && y1 <= VIEW.y2;
    if (!touches) continue;
    if (h === height) touchedRoot.push([x1, x2, y1, y2]);
    if (h === 0) found.push(id);
    else walk(id, h - 1);
  }
};
walk(1, height);
found.sort((a, b) => a - b);
console.log(`  the view touches ${touchedRoot.length} of the ${node(1).length} root boxes and they overlap each other`);
for (const [x1, x2, y1, y2] of touchedRoot) console.log(`    x ${km(x1).padStart(5)} to ${km(x2).padStart(5)} km  y ${km(y1)} to ${km(y2)} km`);
console.log(`  R*Tree query returned ${inView.length} chargers`);
console.log(`  the walk read root 1  inner ${visited[1]} of ${counts[1]}  leaf ${visited[0]} of ${counts[0]}  and checked ${checked} boxes`);
const plain = db.prepare("SELECT id FROM chargers_plain WHERE x BETWEEN ? AND ? AND y BETWEEN ? AND ? ORDER BY id").all(VIEW.x1, VIEW.x2, VIEW.y1, VIEW.y2).map((r) => r.id);
console.log(`  full scan of chargers_plain checked ${ROWS} rows on ${pageCount("chargers_plain")} pages`);
console.log(`  same answer from all three: ${inView.join() === found.join() && found.join() === plain.join()}`);
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
console.log(`  plan R*Tree  ${plan("SELECT id FROM chargers WHERE min_x >= 1 AND max_x <= 2 AND min_y >= 3 AND max_y <= 4")}`);
console.log(`  plan plain   ${plan("SELECT id FROM chargers_plain WHERE x BETWEEN 1 AND 2 AND y BETWEEN 3 AND 4")}`);

const CAR = { x: 130000, y: 440000 };
const K = 5;
console.log(`\n3. Nearest ${K} chargers to a car at x ${km(CAR.x)} km y ${km(CAR.y)} km`);
const boxDistance = (x1, x2, y1, y2) => {
  const dx = Math.max(x1 - CAR.x, 0, CAR.x - x2);
  const dy = Math.max(y1 - CAR.y, 0, CAR.y - y2);
  return Math.hypot(dx, dy);
};
const queue = [{ d: 0, kind: "node", no: 1, h: height }];
const nearest = [];
const steps = [];
let nodesOpened = 0;
let measured = 0;
while (queue.length && nearest.length < K) {
  queue.sort((a, b) => a.d - b.d || (a.kind === "point" ? -1 : 1) - (b.kind === "point" ? -1 : 1) || a.no - b.no);
  const item = queue.shift();
  if (item.kind === "point") {
    nearest.push(item);
    steps.push(`charger ${item.no}`.padEnd(14) + `${km(item.d).padStart(5)} km`);
    continue;
  }
  nodesOpened++;
  steps.push(`${levelNames[item.h]} node`.padEnd(14) + `${km(item.d).padStart(5)} km`);
  for (const [id, x1, x2, y1, y2] of node(item.no)) {
    measured++;
    queue.push({ d: boxDistance(x1, x2, y1, y2), kind: item.h === 0 ? "point" : "node", no: id, h: item.h - 1 });
  }
}
console.log("  the queue hands out boxes and chargers closest first");
for (const line of steps) console.log(`    ${line}`);
console.log(`  opened ${nodesOpened} nodes and measured ${measured} distances`);
const all = db.prepare("SELECT id, x, y FROM chargers_plain").all().map((r) => ({ no: r.id, d: Math.hypot(r.x - CAR.x, r.y - CAR.y) }));
all.sort((a, b) => a.d - b.d || a.no - b.no);
console.log(`  full scan measured ${all.length} distances and sorted them`);
console.log(`  same answer: ${all.slice(0, K).map((n) => n.no).join() === nearest.map((n) => n.no).join()}`);

console.log("\n4. One charger cannot have two active bookings that overlap");
db.exec(`
  CREATE TABLE bookings (
    id         INTEGER PRIMARY KEY,
    charger_id INTEGER NOT NULL,
    starts_min INTEGER NOT NULL,
    ends_min   INTEGER NOT NULL,
    status     TEXT NOT NULL DEFAULT 'active',
    CHECK (starts_min < ends_min)
  );
  CREATE INDEX bookings_charger ON bookings (charger_id, starts_min);
  CREATE TRIGGER bookings_no_overlap BEFORE INSERT ON bookings
  WHEN NEW.status = 'active'
  BEGIN
    SELECT RAISE(ABORT, 'overlaps an active booking on this charger')
    WHERE EXISTS (
      SELECT 1 FROM bookings b
      WHERE b.charger_id = NEW.charger_id AND b.status = 'active'
        AND b.starts_min < NEW.ends_min AND NEW.starts_min < b.ends_min
    );
  END;
`);
const hhmm = (m) => `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`;
const slot = (s, e) => `[${hhmm(s)}, ${hhmm(e)})`;
const book = db.prepare("INSERT INTO bookings (charger_id, starts_min, ends_min) VALUES (?, ?, ?)");
const clash = db.prepare("SELECT charger_id, starts_min, ends_min FROM bookings WHERE charger_id = ? AND status = 'active' AND starts_min < ? AND ? < ends_min ORDER BY starts_min LIMIT 1");
const tryBook = (charger, s, e, why) => {
  try {
    book.run(charger, s, e);
    console.log(`  ${charger} ${slot(s, e)}  saved     ${why}`);
  } catch (err) {
    const c = clash.get(charger, e, s);
    console.log(`  ${charger} ${slot(s, e)}  refused   clashes with ${slot(c.starts_min, c.ends_min)}`);
  }
};
tryBook(4117, 1080, 1125, "first booking");
tryBook(4117, 1110, 1155, "");
tryBook(4117, 1125, 1170, "starts as the first one ends");
tryBook(4118, 1110, 1155, "another charger");
db.prepare("UPDATE bookings SET status = 'cancelled' WHERE charger_id = 4117 AND starts_min = 1080").run();
console.log(`  4117 ${slot(1080, 1125)}  cancelled`);
tryBook(4117, 1090, 1120, "the cancelled row no longer blocks");
tryBook(4117, 1115, 1135, "");

console.log("\n5. R*Tree stores 32 bit floats and rounds outward");
db.exec("CREATE VIRTUAL TABLE pins USING rtree(id, min_lat, max_lat)");
db.prepare("INSERT INTO pins VALUES (1, ?, ?)").run(18.98765432, 18.98765432);
const pin = db.prepare("SELECT min_lat, max_lat FROM pins").get();
console.log(`  stored 18.98765432 as min ${pin.min_lat.toFixed(8)} and max ${pin.max_lat.toFixed(8)}`);
```

Save the file as gist_index.mjs and run `node gist_index.mjs` in a terminal.

```plaintext
1. 20000 chargers in an R*Tree
  levels 3  nodes 601  root 1  inner 18  leaf 582
  each inner entry is a box that covers every charger below it

2. Map view x 115.0 to 121.0 km and y 538.0 to 542.0 km
  the view touches 3 of the 18 root boxes and they overlap each other
    x   6.0 to 239.2 km  y 487.1 to 546.8 km
    x   2.6 to 154.0 km  y 540.7 to 727.0 km
    x  20.3 to 162.6 km  y 540.4 to 553.7 km
  R*Tree query returned 168 chargers
  the walk read root 1  inner 3 of 18  leaf 14 of 582  and checked 616 boxes
  full scan of chargers_plain checked 20000 rows on 76 pages
  same answer from all three: true
  plan R*Tree  SCAN chargers VIRTUAL TABLE INDEX 2:D0B1D2B3
  plan plain   SCAN chargers_plain

3. Nearest 5 chargers to a car at x 130.0 km y 440.0 km
  the queue hands out boxes and chargers closest first
    root node       0.0 km
    inner node      0.0 km
    leaf node       2.4 km
    charger 16710   3.6 km
    leaf node       4.9 km
    charger 10615   7.2 km
    charger 9995    7.8 km
    charger 8060    8.0 km
    leaf node      11.8 km
    charger 16340  17.4 km
  opened 5 nodes and measured 155 distances
  full scan measured 20000 distances and sorted them
  same answer: true

4. One charger cannot have two active bookings that overlap
  4117 [18:00, 18:45)  saved     first booking
  4117 [18:30, 19:15)  refused   clashes with [18:00, 18:45)
  4117 [18:45, 19:30)  saved     starts as the first one ends
  4118 [18:30, 19:15)  saved     another charger
  4117 [18:00, 18:45)  cancelled
  4117 [18:10, 18:40)  saved     the cancelled row no longer blocks
  4117 [18:35, 18:55)  refused   clashes with [18:10, 18:40)

5. R*Tree stores 32 bit floats and rounds outward
  stored 18.98765432 as min 18.98765373 and max 18.98765564
```

Here is what each part of the code does.

1. **The load.** Puts each charger into an R*Tree and a plain table.
2. **node.** Reads one node from chargers_node through rtreenode so the walk sees what SQLite stores.
3. **walk.** Enters every box that touches the map view and counts nodes.
4. **The queue.** Opens the closest box or charger first as GiST does for the distance operator.
5. **bookings_no_overlap.** Refuses an active booking whose half open slot crosses another on the same charger.

Notice that the view read 18 nodes where the scan read all 20,000 rows. The queue opened a leaf at 11.8 km before the fifth charger at 17.4 km because that leaf might have held a closer one. SQLite allows one writer at a time so its trigger cannot race. PostgreSQL needs EXCLUDE for that.

Try these changes yourself.

1. Move the car to x 170 km and y 540 km and count the nodes opened.
2. Grow the map view to 30 km by 20 km and compare leaf pages read.
3. Add a BEFORE UPDATE trigger so moving a booking cannot clash.

---

## 12. Common Mistakes

Watch for these in booking and map features.

- Checking for a clash in app code and then inserting.
- Dropping charger_id from the rule to dodge the btree_gist error.
- Allowing NULL or empty ranges that slip past EXCLUDE.
- Expecting a B tree on start and end columns to serve overlap.
- Reading point distance on latitude and longitude as kilometres.

---

## 13. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a GiST index? | A balanced tree whose inner entries hold bounds that cover their children. |
| Why can one search visit several branches? | Sibling bounds can overlap so more than one child may hold a match. |
| How does GiST find nearest neighbours? | A queue ordered by distance opens the closest box first and stops after K rows. |
| Why does a room and time EXCLUDE need btree_gist? | Plain integers have no GiST operator class for equals. |
| GiST or GIN for full text search? | GIN in most cases because GiST is lossy. |
| When is SP-GiST a better fit? | Data that splits with no overlap and needs one column. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- GiST inner entries are bounds and a search enters every child that may match.
- It serves shapes and ranges and tsvector and scalars through btree_gist.
- Ranges answer overlap and contains and adjacent.
- ORDER BY distance with LIMIT runs as an Index Scan nearest first.
- EXCLUDE with equality and overlap stops double bookings even under races.
- Circles and polygons and text signatures are lossy and need a recheck.

The next lesson **BRIN Index** goes the other way with one tiny summary for each block range of a huge table.
